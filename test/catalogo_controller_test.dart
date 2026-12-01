import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horta/controllers/catalogo_controller.dart';
import 'package:horta/data/catalogo_api_service.dart';
import 'package:horta/data/catalogo_hortalicas.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('o catálogo local mantém as novas hortaliças visíveis', () async {
    final controller = CatalogoController(
      apiService: CatalogoApiService(
        client: MockClient((_) async => http.Response('', 404)),
      ),
    );
    addTearDown(controller.dispose);

    expect(controller.catalogoExibido, hasLength(catalogoHortalicas.length));
    expect(
      controller.catalogoExibido.map((item) => item.id),
      containsAll(['brocolis', 'espinafre', 'abobrinha', 'quiabo', 'alho']),
    );

    await controller.buscar('brocolis');

    expect(
      controller.resultadosBusca.map((item) => item.id),
      contains('brocolis'),
    );
  });

  test(
    'a busca atualiza a mesma hortaliça usada pelo catálogo e cultivo',
    () async {
      final liberarCargaInicial = Completer<void>();
      var consultasCenoura = 0;
      final client = MockClient((request) async {
        switch (request.url.path) {
          case '/crops/carrot.json':
            if (++consultasCenoura == 1) {
              await liberarCargaInicial.future;
              return http.Response('', 404);
            }
            return http.Response(
              jsonEncode({
                'description': 'Descrição da cenoura fornecida pela API',
                'sun_requirements': 'Luminosidade fornecida pela API',
                'openfarm_data': {
                  'attributes': {'name': 'Carrot'},
                },
              }),
              200,
            );
          case '/crops/carrot/photos.json':
            return http.Response(
              jsonEncode([
                {'fullsize_url': 'https://example.com/cenoura.jpg'},
              ]),
              200,
            );
          default:
            return http.Response('', 404);
        }
      });
      final controller = CatalogoController(
        apiService: CatalogoApiService(client: client),
      );
      addTearDown(controller.dispose);

      final local = controller.hortalicaPorId('cenoura')!;
      controller.alternarFavorito(local.id);

      await controller.buscar('carrot');

      final atualizado = controller.resultadosBusca.single;
      expect(atualizado.id, local.id);
      expect(atualizado.nome, local.nome);
      expect(atualizado.nomeCientifico, local.nomeCientifico);
      expect(atualizado.dicasSoloVaso, local.dicasSoloVaso);
      expect(atualizado.imageUrl, 'https://example.com/cenoura.jpg');
      expect(atualizado.descricao, 'Descrição da cenoura fornecida pela API');
      expect(atualizado.luminosidade, 'Luminosidade fornecida pela API');
      expect(controller.hortalicaPorId(local.id), same(atualizado));
      expect(controller.favoritos.single, same(atualizado));
      expect(
        controller.catalogoExibido.where((item) => item.id == local.id).single,
        same(atualizado),
      );

      controller.marcarEmCultivo(atualizado.id);
      final cargaInicial = Completer<void>();
      controller.addListener(cargaInicial.complete);
      liberarCargaInicial.complete();
      await cargaInicial.future;

      expect(controller.hortalicaPorId(local.id), same(atualizado));
      expect(controller.estaEmCultivo(local.id), isTrue);
      expect(controller.favoritos, isEmpty);
    },
  );
}

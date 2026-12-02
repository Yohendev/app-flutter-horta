import 'dart:convert';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horta/main.dart';
import 'package:horta/services/plant_ai_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('PlantAiApiService envia imagem ao servidor proxy e interpreta JSON', () async {
    late Map<String, dynamic> corpoEnviado;
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://horta-ia-api.onrender.com/api/analisar-planta');
      expect(request.method, 'POST');
      corpoEnviado = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'status': 'doente',
          'doenca': 'Pulgões',
          'confianca': 0.92,
          'severidade': 'moderada',
          'resumo': 'Pequenos insetos nas folhas novas.',
          'recomendacao': 'Aplique calda de sabão neutro ao entardecer.',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final service = PlantAiApiService(
      baseUrl: 'https://horta-ia-api.onrender.com/',
      client: client,
    );
    final fotoFake = XFile.fromData(
      Uint8List.fromList([1, 2, 3, 4]),
      name: 'folha.jpg',
      path: 'folha.jpg',
    );

    final resultado = await service.analisarPlanta(
      fotoFake,
      const ['Pulgões', 'Oídio'],
      plantaNome: 'Alface crespa',
    );

    expect(corpoEnviado['mimeType'], 'image/jpeg');
    expect(corpoEnviado['plantaNome'], 'Alface crespa');
    expect(corpoEnviado['doencasListadas'], ['Pulgões', 'Oídio']);
    expect(resultado.status, 'doente');
    expect(resultado.doenca, 'Pulgões');
    expect(resultado.confianca, 0.92);
    expect(resultado.severidade, 'moderada');
    expect(resultado.recomendacao, contains('sabão neutro'));
  });

  test('PlantAiApiService falha com mensagem clara sem URL ou em erro HTTP', () async {
    final semUrl = PlantAiApiService(baseUrl: '');
    final foto = XFile.fromData(Uint8List.fromList([1, 2]), path: 'a.jpg');
    expect(
      () => semUrl.analisarPlanta(foto, const ['Pulgões']),
      throwsA(
        predicate<Exception>(
          (e) => e.toString().contains('Servidor de IA não configurado'),
        ),
      ),
    );

    final rateLimited = PlantAiApiService(
      baseUrl: 'https://horta-ia-api.onrender.com',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'erro': 'Muitas requisições em pouco tempo.'}),
          429,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    );
    expect(
      () => rateLimited.analisarPlanta(foto, const ['Pulgões']),
      throwsA(
        predicate<Exception>(
          (e) => e.toString().contains('Muitas requisições'),
        ),
      ),
    );
  });

  testWidgets('exibe botão de galeria no scanner e campo de URL do servidor no Perfil', (
    tester,
  ) async {
    const camera = MethodChannel('plugins.flutter.io/camera');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(camera, (_) async => <Map<String, Object?>>[]);
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(camera, null),
    );

    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('pick-gallery')), findsOneWidget);
    expect(find.byTooltip('Escolher foto da galeria'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();

    expect(find.text('URL do servidor de IA'), findsOneWidget);
  });
}

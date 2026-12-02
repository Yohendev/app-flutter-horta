import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horta/controllers/diario_controller.dart';
import 'package:horta/controllers/preferencias_controller.dart';
import 'package:horta/main.dart';
import 'package:horta/modelos/hortalica_catalogo.dart';
import 'package:horta/modelos_horta.dart';
import 'package:horta/services/horta_storage_service.dart';

void main() {
  test('exporta e restaura backup JSON completo com HortaStorageService', () {
    final storage = HortaStorageService();
    final jardineiro = Jardineiro(nome: 'Júlia', email: 'julia@example.com');
    final horta = jardineiro.criarHorta('Horta da Varanda');
    final planta = horta.plantar(
      apelido: 'Manjericão',
      dataPlantio: DateTime(2026, 11, 10),
      especie: EspeciePlanta(
        nomePopular: 'Manjericão',
        nomeCientifico: 'Ocimum basilicum',
        catalogoId: 'manjericao',
      ),
    );
    planta.agendarCuidado(TipoCuidado.rega, DateTime(2026, 11, 10))
        .concluir(DateTime(2026, 11, 10));
    planta.agendarCuidado(TipoCuidado.luz, DateTime(2026, 11, 10));

    final diario = DiarioController()
      ..adicionar(
        plantaId: planta.id,
        plantaNome: planta.apelido,
        tipo: TipoRegistroDiario.poda,
        data: DateTime(2026, 11, 15),
        notas: 'Poda das pontas florais',
      );
    final prefs = PreferenciasController()
      ..atualizarPerfil(nomeJardineiro: 'Maria', nomeHorta: 'Horta da Varanda');

    final json = storage.montarBackupJson(
      plantasAtivas: [planta],
      diario: diario,
      preferencias: prefs,
      favoritos: const ['tomate-cereja'],
      fases: const {'manjericao': FaseCrescimento.vegetativo},
    );

    final restaurado = storage.decodificarBackupJson(json);
    expect(restaurado, isNotNull);
    expect(restaurado!.plantas, hasLength(1));
    expect(restaurado.plantas.first.apelido, 'Manjericão');
    expect(restaurado.plantas.first.regada, isTrue);
    expect(restaurado.plantas.first.luzConcluida, isFalse);
    expect(restaurado.registrosDiario, hasLength(1));
    expect(restaurado.favoritos, ['tomate-cereja']);
    expect(restaurado.fases['manjericao'], FaseCrescimento.vegetativo);
    expect(restaurado.preferencias['nomeJardineiro'], 'Maria');

    expect(storage.decodificarBackupJson('invalido'), isNull);
  });

  testWidgets('filtra plantas por status de saúde na aba Plantas', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.text('Plantas'));
    await tester.pumpAndSettle();

    expect(find.text('Alface crespa'), findsOneWidget);

    await tester.ensureVisible(find.text('Saudáveis'));
    await tester.tap(find.text('Saudáveis'));
    await tester.pumpAndSettle();
    expect(find.text('Alface crespa'), findsNothing);
    expect(find.text('Nenhuma planta encontrada.'), findsOneWidget);

    await tester.ensureVisible(find.text('Precisa de cuidado'));
    await tester.tap(find.text('Precisa de cuidado'));
    await tester.pumpAndSettle();
    expect(find.text('Alface crespa'), findsOneWidget);

    await tester.ensureVisible(find.text('Todas'));
    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    expect(find.text('Alface crespa'), findsOneWidget);
  });

  testWidgets('exibe previsão de colheita nos detalhes e abre backup no Perfil', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.text('Alface crespa'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('Previsão de colheita'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Previsão de colheita'), findsOneWidget);

    Navigator.of(tester.element(find.byType(PlantDetailPage))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Backup e restauração'));
    await tester.pumpAndSettle();

    expect(find.text('Copiar backup JSON'), findsOneWidget);
    expect(find.text('Restaurar dados'), findsOneWidget);
  });
}

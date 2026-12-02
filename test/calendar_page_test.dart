import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horta/controllers/diario_controller.dart';
import 'package:horta/data/catalogo_hortalicas.dart';
import 'package:horta/main.dart';
import 'package:horta/modelos_horta.dart';

void main() {
  test('calcula estimativa de colheita e gerencia registros no DiarioController', () {
    final jardineiro = Jardineiro(nome: 'Júlia', email: 'julia@example.com');
    final horta = jardineiro.criarHorta('Horta');
    final especie = EspeciePlanta(
      nomePopular: 'Alface',
      nomeCientifico: 'Lactuca sativa',
      catalogoId: 'alface',
    );
    final plantio = DateTime(2026, 11, 1);
    final planta = horta.plantar(
      apelido: 'Alface crespa',
      dataPlantio: plantio,
      especie: especie,
    );
    final hortalica = catalogoHortalicas.firstWhere((h) => h.id == 'alface');

    final estimativa = DiarioController.calcularEstimativaColheita(
      planta,
      hortalica,
      referencia: DateTime(2026, 11, 16),
    );
    expect(estimativa.diasCultivo, 15);
    expect(estimativa.cicloTotalDias, greaterThan(0));
    expect(estimativa.progresso, inInclusiveRange(0.0, 1.0));

    final diario = DiarioController();
    diario.adicionar(
      plantaId: planta.id,
      plantaNome: planta.apelido,
      tipo: TipoRegistroDiario.adubacao,
      data: DateTime(2026, 11, 16),
      notas: 'Húmus orgânico aplicado',
    );
    expect(diario.registros, hasLength(1));
    expect(diario.filtrar(dia: DateTime(2026, 11, 16)), hasLength(1));
    expect(diario.filtrar(dia: DateTime(2026, 11, 17)), isEmpty);

    diario.remover(diario.registros.first.id);
    expect(diario.registros, isEmpty);
  });

  testWidgets('abre o calendário pela Home, registra cuidado e filtra por dia', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.text('Calendário'));
    await tester.pumpAndSettle();

    expect(find.text('Calendário da horta'), findsOneWidget);
    expect(find.textContaining('Previsão de colheita'), findsOneWidget);
    expect(find.text('Diário de cuidados'), findsOneWidget);

    await tester.tap(find.text('Registrar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Adubação').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      'Composto orgânico na alface',
    );
    await tester.tap(find.text('Salvar no calendário'));
    await tester.pumpAndSettle();

    expect(find.text('Composto orgânico na alface'), findsOneWidget);

    await tester.tap(find.text('Hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Ver todos'), findsOneWidget);
    expect(find.text('Composto orgânico na alface'), findsOneWidget);

    await tester.tap(find.text('Ver todos'));
    await tester.pumpAndSettle();
    expect(find.text('Diário de cuidados'), findsOneWidget);
  });

  testWidgets('abre o calendário pelo Perfil', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu calendário'));
    await tester.pumpAndSettle();

    expect(find.text('Calendário da horta'), findsOneWidget);
  });
}

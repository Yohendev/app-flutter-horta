import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horta/data/catalogo_hortalicas.dart';
import 'package:horta/main.dart';
import 'package:horta/modelos/hortalica_catalogo.dart';

void main() {
  testWidgets('mostra mensagem quando a pesquisa não encontra hortaliça', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.scrollUntilVisible(
      find.text('O que cultivar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField).last, 'banana-de-fogo');
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma hortaliça encontrada.'), findsOneWidget);
  });

  testWidgets('pesquisa hortaliças pelo nome', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.scrollUntilVisible(
      find.text('O que cultivar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField).last, 'cenoura');
    await tester.pumpAndSettle();

    expect(find.text('Cenoura'), findsWidgets);
    expect(find.text('Alface'), findsNothing);
  });

  testWidgets('abre o Início por Plantas e cultiva a cenoura do catálogo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    Future<void> tocar(String texto) async {
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    await tocar('Plantas');
    await tocar('Adicionar hortaliça');
    expect(find.text('Sua horta'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    final inicio = tester.widget<Text>(find.text('Início'));
    expect(inicio.style?.fontWeight, FontWeight.w700);

    await tester.scrollUntilVisible(
      find.text('O que cultivar'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'cenoura');
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Cenoura'),
      200,
      scrollable: scroll,
    );
    await tocar('Cenoura');

    final cenoura = catalogoHortalicas.singleWhere(
      (item) => item.id == 'cenoura',
    );
    expect(find.text(cenoura.descricao), findsOneWidget);
    expect(find.text(cenoura.luminosidade), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Adicionar ao cultivo'),
      200,
      scrollable: scroll,
    );
    await tocar('Adicionar ao cultivo');
    expect(find.text('Já está em minhas plantas'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar('Plantas');

    await tester.enterText(find.byType(TextField), 'CEN');
    await tester.pumpAndSettle();
    expect(find.text('Alface crespa'), findsNothing);
    await tocar('Cenoura');
    expect(find.text(cenoura.nomeCientifico), findsOneWidget);
    expect(find.textContaining('0 dias de cultivo'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(cenoura.dicasSoloVaso),
      200,
      scrollable: scroll,
    );
    expect(find.text(cenoura.descricao), findsOneWidget);
    expect(find.text(cenoura.luminosidade), findsOneWidget);
    expect(find.text(cenoura.temperatura), findsOneWidget);
    expect(find.text('Colheita: ${cenoura.tempoColheita}'), findsOneWidget);
    expect(find.text('A cada 2 dias'), findsNothing);
  });

  testWidgets('busca apenas plantas do cultivo e restaura a lista ao limpar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    Future<void> tocar(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tocar(find.text('Plantas'));
    await tocar(find.text('Cadastrar planta livre'));
    await tester.enterText(find.byType(TextFormField).first, 'Hortelã');
    await tocar(find.text('Adicionar'));

    final seletorFase = find.byType(DropdownButtonFormField<FaseCrescimento>);
    await tocar(seletorFase);
    await tocar(find.text('Vegetativo').last);

    Future<void> buscar(String termo) async {
      await tester.enterText(find.byType(TextField), termo);
      await tester.pumpAndSettle();
    }

    await buscar('  HORTELA  ');
    expect(find.text('Hortelã'), findsOneWidget);
    expect(find.text('Alface crespa'), findsNothing);
    await buscar('hortela\u0303');
    expect(find.text('Hortelã'), findsOneWidget);
    await buscar('ÁLF');
    expect(find.text('Alface crespa'), findsOneWidget);
    expect(find.text('Hortelã'), findsNothing);
    await buscar('Cenoura');
    expect(find.text('Nenhuma planta encontrada.'), findsOneWidget);
    expect(find.text('Na sua lista de desejos'), findsOneWidget);
    expect(find.text('Adicionar hortaliça'), findsOneWidget);

    await tocar(find.byTooltip('Limpar busca'));
    expect(find.text('Alface crespa'), findsOneWidget);
    expect(find.text('Hortelã'), findsOneWidget);
    expect(find.text('Nenhuma planta encontrada.'), findsNothing);
    expect(
      tester.state<FormFieldState<FaseCrescimento>>(seletorFase).value,
      FaseCrescimento.vegetativo,
    );
  });

  testWidgets('favorita no catálogo e move da lista de desejos', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.scrollUntilVisible(
      find.text('O que cultivar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manjericão').first);
    await tester.pumpAndSettle();
    expect(find.text('Ocimum basilicum'), findsOneWidget);

    await tester.tap(find.byTooltip('Adicionar à lista de desejos').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remover da lista de desejos'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantas'));
    await tester.pumpAndSettle();
    final cultivar = find.byKey(const ValueKey('wishlist-cultivar-manjericao'));
    await tester.ensureVisible(cultivar);
    await tester.pumpAndSettle();
    await tester.tap(cultivar);
    await tester.pumpAndSettle();
    expect(cultivar, findsNothing);
    expect(find.text('Manjericão'), findsOneWidget);
  });

  testWidgets('shows the garden dashboard', (tester) async {
    await tester.pumpWidget(const HortaApp());

    expect(find.text('Sua horta'), findsOneWidget);
    expect(find.text('Alface crespa'), findsOneWidget);
    expect(find.text('Cuidados de hoje'), findsOneWidget);
  });

  testWidgets('opens the plant detail', (tester) async {
    await tester.pumpWidget(const HortaApp());
    await tester.tap(find.text('Alface crespa').first);
    await tester.pumpAndSettle();

    expect(find.text('Próximo cuidado'), findsOneWidget);
    expect(find.text('Precisa ser regada'), findsWidgets);
  });

  testWidgets('shows the same watering state on both screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Planta regada'), findsWidgets);

    await tester.tap(find.text('Alface crespa'));
    await tester.pumpAndSettle();
    expect(find.text('Planta regada'), findsWidgets);

    expect(find.textContaining('Última rega:'), findsOneWidget);
    await tester.tap(find.text('Desfazer rega'));
    await tester.pumpAndSettle();
    expect(find.text('Precisa ser regada'), findsWidgets);
  });

  testWidgets('renders the simulated scan result', (tester) async {
    simularDispositivoSemCamera(tester);
    await tester.pumpWidget(const HortaApp());
    await tester.tap(find.byIcon(Icons.document_scanner_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scan-leaf')));
    await tester.pumpAndSettle();

    expect(find.text('Alface identificada'), findsOneWidget);
    expect(find.text('Possível falta de nitrogênio'), findsOneWidget);
    expect(find.text('Adicione composto orgânico ao solo.'), findsOneWidget);
  });

  testWidgets('reflete cuidados, tratamento, reavaliação e arquivamento', (
    tester,
  ) async {
    simularDispositivoSemCamera(tester);
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    Future<void> tocar(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tocar(find.byType(Switch));
    await tocar(find.text('Alface crespa'));
    expect(find.text('Precisa ser regada'), findsWidgets);
    await tocar(find.byIcon(Icons.arrow_back_rounded));
    await tocar(find.byTooltip('Concluir cuidado de luz'));
    await tocar(find.text('Alface crespa'));
    expect(find.text('Saudável'), findsOneWidget);
    await tocar(find.byIcon(Icons.arrow_back_rounded));

    final scanner = find.byType(FloatingActionButton);
    final disparador = find.byKey(const ValueKey('scan-leaf'));
    await tocar(scanner);
    await tocar(disparador);
    await tocar(find.text('Concluir'));
    await tocar(find.text('Alface crespa'));
    expect(find.text('Com deficiência'), findsOneWidget);
    await tocar(find.text('Registrar tratamento'));
    await tester.enterText(find.byType(TextField), 'Composto aplicado');
    await tocar(find.text('Registrar'));
    expect(find.text('Em recuperação'), findsOneWidget);
    await tocar(find.byIcon(Icons.arrow_back_rounded));

    await tocar(scanner);
    await tocar(disparador);
    await tocar(find.text('Sem deficiência'));
    await tocar(find.text('Sem deficiência na reavaliação simulada'));
    await tocar(find.text('Alface crespa'));
    expect(find.text('Saudável'), findsOneWidget);
    await tocar(find.byTooltip('Opções da planta'));
    await tocar(find.text('Arquivar planta'));
    await tocar(find.text('Arquivar'));
    expect(find.text('Nenhuma planta no cultivo ativo.'), findsOneWidget);
    expect(scanner, findsNothing);
    await tocar(find.text('Adicionar planta'));
    await tester.enterText(find.byType(TextFormField).first, 'Hortelã');
    await tocar(find.text('Adicionar'));
    expect(find.text('Hortelã'), findsWidgets);
    expect(scanner, findsOneWidget);
    await tocar(find.text('Plantas'));
    expect(find.text('Hortelã'), findsOneWidget);
    expect(find.text('Alface crespa'), findsNothing);
  });

  testWidgets('cadastra planta livre e preserva as demais plantas do cultivo', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    Future<void> tocar(String texto) async {
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    await tocar('Ver tudo');
    await tocar('Cadastrar planta livre');
    await tocar('Adicionar');
    expect(find.text('Informe o nome da planta.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Manjericão');
    await tester.enterText(find.byType(TextFormField).last, 'Ocimum basilicum');
    await tocar('Adicionar');
    expect(find.text('Alface crespa'), findsOneWidget);
    await tocar('Início');
    expect(find.text('Manjericão'), findsWidgets);
    await tocar('Plantas');
    await tocar('Alface crespa');
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tocar('Início');
    expect(find.text('Alface crespa'), findsOneWidget);
    await tocar('Plantas');
    await tocar('Manjericão');
    expect(find.text('Ocimum basilicum'), findsOneWidget);
    await tester.tap(find.byTooltip('Opções da planta'));
    await tester.pumpAndSettle();
    await tocar('Arquivar planta');
    await tocar('Arquivar');
    expect(find.text('Manjericão'), findsNothing);
    await tocar('Início');
    expect(find.text('Alface crespa'), findsOneWidget);
  });
}

void simularDispositivoSemCamera(WidgetTester tester) {
  const camera = MethodChannel('plugins.flutter.io/camera');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(camera, (chamada) async {
    expect(chamada.method, 'availableCameras');
    return <Map<String, Object?>>[];
  });
  addTearDown(() => messenger.setMockMethodCallHandler(camera, null));
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horta/data/conteudo_guia.dart';
import 'package:horta/main.dart';

void main() {
  test('carrega o conteúdo tipado dos arquivos JSON locais', () async {
    final conteudo = await ConteudoGuiaRepository().carregar();

    expect(conteudo.guias, hasLength(3));
    expect(conteudo.artigos, hasLength(4));
    expect(conteudo.categoriasDiagnostico, hasLength(6));
    expect(
      conteudo.categoriasDiagnostico
          .map((categoria) => categoria.nome)
          .toList(),
      ['Folhas', 'Plantas', 'Caule', 'Flores', 'Frutas', 'Pragas'],
    );
    expect(
      conteudo.categoriasDiagnostico
          .map((categoria) => categoria.problemas.length)
          .reduce((a, b) => a + b),
      21,
    );
  });

  Future<void> abrirGuia(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1100));
    await tester.pumpWidget(const HortaApp());
    await tester.tap(find.text('Guia'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final visibleTexts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .toList();
    expect(visibleTexts, contains('Guias de cuidado'), reason: '$visibleTexts');
  }

  testWidgets('abre e conclui a leitura de um guia de cuidado', (tester) async {
    await abrirGuia(tester);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.tap(find.text('Como regar sem exagerar'));
    await tester.pumpAndSettle();

    expect(find.text('Confira o solo antes'), findsOneWidget);
    expect(find.text('Dica prática'), findsOneWidget);
    expect(find.byTooltip('Fechar artigo'), findsOneWidget);
    expect(find.text('Guia'), findsOneWidget);

    await tester.tap(find.text('Concluir leitura'));
    await tester.pumpAndSettle();

    expect(find.text('Guias de cuidado'), findsOneWidget);
  });

  testWidgets('filtra problemas por parte da planta e abre um diagnóstico', (
    tester,
  ) async {
    await abrirGuia(tester);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.scrollUntilVisible(
      find.text('Doenças comuns e diagnóstico'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doenças comuns e diagnóstico'));
    await tester.pumpAndSettle();

    expect(find.text('Folhas'), findsOneWidget);
    await tester.drag(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.horizontal,
      ),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pragas'));
    await tester.pumpAndSettle();
    expect(find.text('Pulgões'), findsOneWidget);

    await tester.tap(find.text('Pulgões'));
    await tester.pumpAndSettle();

    expect(find.text('O que é / sintomas visuais'), findsOneWidget);
    expect(find.text('Principais causas'), findsOneWidget);
    expect(find.text('Como tratar e prevenir'), findsOneWidget);
  });

  testWidgets('abre um artigo completo da seção para explorar', (tester) async {
    await abrirGuia(tester);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.scrollUntilVisible(
      find.text('Compostagem para iniciantes'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compostagem para iniciantes'));
    await tester.pumpAndSettle();

    expect(find.text('Solo e compostagem'), findsOneWidget);
    expect(find.text('O que pode e o que deve ficar de fora'), findsOneWidget);
    expect(find.text('Dica prática'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horta/main.dart';

void main() {
  testWidgets('abre central de lembretes pelo sino da Home e rega planta', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Central de lembretes'), findsOneWidget);
    expect(find.text('Alface crespa'), findsWidgets);

    await tester.tap(find.text('Regar'));
    await tester.pumpAndSettle();

    expect(find.text('Planta regada'), findsOneWidget);
  });

  testWidgets('edita perfil e abre calculadora botânica pelo Perfil', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const HortaApp());

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calculadora botânica'));
    await tester.pumpAndSettle();
    expect(find.text('Calculadora botânica'), findsWidgets);
    expect(find.textContaining('Volume total:'), findsOneWidget);

    await tester.tap(find.text('Calcular adubação para este vaso'));
    await tester.pumpAndSettle();
    expect(find.text('Húmus de minhoca'), findsOneWidget);

    await tester.tap(find.byTooltip('Fechar calculadora'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Configurações'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Carlos Silva');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(find.text('Carlos Silva'), findsOneWidget);
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Bom dia, Carlos'), findsOneWidget);
  });
}

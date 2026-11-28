import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_subrede/main.dart';

Future<void> calcular(WidgetTester tester, String entrada) async {
  // Tela alta para que todo o resultado seja construído pela ListView.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const CalculadoraApp());
  await tester.enterText(find.byKey(const Key('ip')), entrada);
  await tester.tap(find.byKey(const Key('calcular')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('calcula e exibe rede, broadcast e hosts', (tester) async {
    await calcular(tester, '192.168.10.37/26');

    expect(find.text('192.168.10.0'), findsOneWidget);
    expect(find.text('192.168.10.63'), findsOneWidget);
    expect(find.text('192.168.10.1'), findsOneWidget);
    expect(find.text('192.168.10.62'), findsOneWidget);
    expect(find.text('62'), findsOneWidget);
  });

  testWidgets('mostra mensagem de erro para IP inválido', (tester) async {
    await calcular(tester, '300.1.1.1/24');

    expect(
      find.text('Cada octeto IPv4 deve estar entre 0 e 255.'),
      findsOneWidget,
    );
    expect(find.text('Resultado IPv4'), findsNothing);
  });
}

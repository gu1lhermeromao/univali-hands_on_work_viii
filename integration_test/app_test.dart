// Testes de integração (PB09): abrem o aplicativo completo em um
// dispositivo ou emulador Android e percorrem os fluxos principais.
// Atenção: foram escritos DEPOIS da implementação (não são um ciclo de TDD).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:calculadora_subrede/main.dart' as app;

/// Área rolável principal da tela.
Finder get pagina => find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

/// Rola a tela até o item aparecer. Passo negativo rola para cima.
Future<void> rolarAte(WidgetTester tester, Finder alvo,
    {double passo = 150}) async {
  await tester.scrollUntilVisible(alvo, passo, scrollable: pagina);
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  await rolarAte(tester, alvo);
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Future<void> digitar(WidgetTester tester, Key campo, String texto) async {
  await rolarAte(tester, find.byKey(campo));
  await tester.enterText(find.byKey(campo), texto);
  await tester.pumpAndSettle();
}

Future<void> abrirECalcular(WidgetTester tester, String entrada) async {
  app.main();
  await tester.pumpAndSettle();
  await digitar(tester, const Key('ip'), entrada);
  await tocar(tester, find.byKey(const Key('calcular')));
}

Future<void> conferir(WidgetTester tester, String texto) async {
  await rolarAte(tester, find.text(texto).first);
  expect(find.text(texto), findsWidgets);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('calcula uma rede IPv4 e divide em 4 sub-redes',
      (tester) async {
    await abrirECalcular(tester, '192.168.10.0/24');
    await conferir(tester, '192.168.10.255');

    await digitar(tester, const Key('quantidade'), '4');
    await tocar(tester, find.byKey(const Key('dividir')));
    for (final rede in [0, 64, 128, 192]) {
      await conferir(tester, '192.168.10.$rede/26');
    }
  });

  testWidgets('recusa a divisão de uma rede /30 em 8', (tester) async {
    await abrirECalcular(tester, '192.168.10.0/30');
    await digitar(tester, const Key('quantidade'), '8');
    await tocar(tester, find.byKey(const Key('dividir')));
    await conferir(tester, 'A rede /30 não comporta 8 sub-redes.');
  });

  testWidgets('mostra erro para IP inválido e limpa a tela', (tester) async {
    const erro = 'Cada octeto IPv4 deve estar entre 0 e 255.';
    await abrirECalcular(tester, '300.1.1.1/24');
    await conferir(tester, erro);

    await rolarAte(tester, find.text('Limpar'), passo: -150);
    await tester.tap(find.text('Limpar'));
    await tester.pumpAndSettle();
    expect(find.text(erro), findsNothing);
    expect(find.text('300.1.1.1/24'), findsNothing);
  });

  testWidgets('calcula um prefixo IPv6', (tester) async {
    await abrirECalcular(tester, '2804:14d:5c80::1/56');
    await conferir(tester, '2804:14d:5c80::/56');
    await conferir(tester, '256 redes /64');
  });
}

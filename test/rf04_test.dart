// RF04 - Dividir uma rede IPv4 em N sub-redes de mesmo tamanho.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_subrede/main.dart';
import 'package:calculadora_subrede/subnet_splitter.dart';

Future<void> dividirNaTela(WidgetTester tester, String quantidade) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const CalculadoraApp());
  await tester.enterText(find.byKey(const Key('ip')), '192.168.10.0/24');
  await tester.tap(find.byKey(const Key('calcular')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('quantidade')), quantidade);
  await tester.tap(find.byKey(const Key('dividir')));
  await tester.pumpAndSettle();
}

void main() {
  group('RF04 - lógica de divisão', () {
    test('/24 em 4 sub-redes gera quatro /26', () {
      final partes = splitSubnet('192.168.10.0/24', 4);
      expect(partes.map((p) => '${p.network}/${p.prefix}'), [
        '192.168.10.0/26',
        '192.168.10.64/26',
        '192.168.10.128/26',
        '192.168.10.192/26',
      ]);
      expect(partes.first.broadcast, '192.168.10.63');
      expect(partes.first.usableHosts, 62);
    });

    test('quantidade que não é potência de 2 usa o próximo tamanho', () {
      final partes = splitSubnet('192.168.10.0/24', 3);
      expect(partes.length, 3);
      expect(partes.every((p) => p.prefix == 26), isTrue);
      expect(partes.last.network, '192.168.10.128');
    });

    test('parte do endereço de rede mesmo se receber um host', () {
      final partes = splitSubnet('192.168.10.37/24', 2);
      expect(partes.first.network, '192.168.10.0');
      expect(partes.last.network, '192.168.10.128');
    });

    test('N acima do espaço disponível gera erro', () {
      expect(() => splitSubnet('192.168.10.0/30', 8),
          throwsA(isA<FormatException>()));
    });

    test('rejeita menos de 2 e mais de 256 sub-redes', () {
      expect(() => splitSubnet('10.0.0.0/8', 1),
          throwsA(isA<FormatException>()));
      expect(() => splitSubnet('10.0.0.0/8', 257),
          throwsA(isA<FormatException>()));
    });
  });

  group('RF04 - tela', () {
    testWidgets('lista as sub-redes calculadas', (tester) async {
      await dividirNaTela(tester, '4');
      for (final rede in [0, 64, 128, 192]) {
        expect(find.text('192.168.10.$rede/26'), findsOneWidget);
      }
    });

    testWidgets('mostra erro para quantidade inválida', (tester) async {
      await dividirNaTela(tester, '1');
      expect(find.text('Informe um número de 2 a 256.'), findsOneWidget);
    });
  });
}

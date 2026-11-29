// Testes de IPv6.
// Atenção: foram escritos DEPOIS da implementação do cálculo IPv6.
import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_subrede/subnet_calculator.dart';

// Casos calculados com a biblioteca ipaddress do Python (fora do app).
// Formato: ('endereço/prefixo', 'início do bloco', 'fim do bloco')
const meusCasos = <(String, String, String)>[
  ('2001:db8:abcd:12::1/64', '2001:db8:abcd:12::', '2001:db8:abcd:12:ffff:ffff:ffff:ffff'),
  ('2001:db8:1234::/48', '2001:db8:1234::', '2001:db8:1234:ffff:ffff:ffff:ffff:ffff'),
  ('fe80::abcd/126', 'fe80::abcc', 'fe80::abcf'),
];

/// Escreve o endereço por extenso, para comparar formas curtas e longas.
String porExtenso(String ip) =>
    calculateIpv6SubnetFromInput('${ip.trim()}/128').expandedAddress;

void main() {
  group('IPv6 - cálculo', () {
    test('2804:14d:5c80::1/56', () {
      final r = calculateIpv6SubnetFromInput('2804:14d:5c80::1/56');
      expect(r.networkPrefix, '2804:14d:5c80::/56');
      expect(r.lastAddress, '2804:14d:5c80:ff:ffff:ffff:ffff:ffff');
      expect(r.subnets64Label, '256 redes /64');
    });

    test('sem prefixo assume /64', () {
      expect(calculateIpv6SubnetFromInput('2001:db8::1').prefix, 64);
    });

    test('/128 tem um único endereço', () {
      final r = calculateIpv6SubnetFromInput('2001:db8::1/128');
      expect(r.firstAddress, '2001:db8::1');
      expect(r.lastAddress, '2001:db8::1');
      expect(r.totalAddressesLabel, '1');
    });
  });

  group('IPv6 - entradas inválidas', () {
    for (final entrada in [
      '2001:db8::1/129',
      '2001::db8::1/64',
      '2001:db8:zzzz::1/64',
      '2001:db8:1/64',
      '',
    ]) {
      test('rejeita "$entrada"', () {
        expect(() => calculateIpv6SubnetFromInput(entrada),
            throwsA(isA<FormatException>()));
      });
    }
  });

  group('IPv6 - casos com valores de referência', () {
    test('há pelo menos 3 casos', () {
      expect(meusCasos.length, greaterThanOrEqualTo(3),
          reason: 'A lista meusCasos precisa de 3 casos.');
    });

    for (final (entrada, inicio, fim) in meusCasos) {
      test('confere $entrada', () {
        final r = calculateIpv6SubnetFromInput(entrada);
        expect(porExtenso(r.firstAddress), porExtenso(inicio));
        expect(porExtenso(r.lastAddress), porExtenso(fim));
      });
    }
  });
}

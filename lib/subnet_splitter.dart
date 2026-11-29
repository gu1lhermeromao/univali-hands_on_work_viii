import 'subnet_calculator.dart';

const int maxSubredes = 256;

/// Divide a rede [cidr] (ex.: 192.168.10.0/24) em [quantidade] sub-redes
/// IPv4 de mesmo tamanho (RF04).
///
/// Quando [quantidade] não é potência de 2, o tamanho usado é o da próxima
/// potência de 2 e apenas as primeiras [quantidade] sub-redes são retornadas.
List<SubnetResult> splitSubnet(String cidr, int quantidade) {
  if (quantidade < 2 || quantidade > maxSubredes) {
    throw const FormatException('Informe um número de 2 a 256.');
  }

  final base = calculateSubnetFromInput(cidr);
  final bitsExtras = (quantidade - 1).bitLength;
  final novoPrefixo = base.prefix + bitsExtras;

  if (novoPrefixo > 32) {
    throw FormatException(
      'A rede /${base.prefix} não comporta $quantidade sub-redes.',
    );
  }

  final inicio = base.network
      .split('.')
      .fold<int>(0, (acc, p) => (acc << 8) | int.parse(p));
  final tamanho = 1 << (32 - novoPrefixo);

  return List.generate(quantidade, (i) {
    final endereco = inicio + i * tamanho;
    final ip = [24, 16, 8, 0].map((s) => (endereco >> s) & 0xFF).join('.');
    return calculateSubnet(ip, '$novoPrefixo');
  });
}

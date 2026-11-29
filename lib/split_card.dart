import 'package:flutter/material.dart';

import 'subnet_calculator.dart';
import 'subnet_splitter.dart';

/// Cartão da tela para dividir a rede calculada em sub-redes (RF04).
class SplitCard extends StatefulWidget {
  const SplitCard({super.key, required this.cidr});

  final String cidr;

  @override
  State<SplitCard> createState() => _SplitCardState();
}

class _SplitCardState extends State<SplitCard> {
  final _quantidade = TextEditingController();
  List<SubnetResult> _partes = const [];
  String? _erro;

  void _dividir() {
    FocusScope.of(context).unfocus();
    setState(() {
      try {
        // Texto que não é número vira 0 e cai na mensagem de limite.
        final n = int.tryParse(_quantidade.text.trim()) ?? 0;
        _partes = splitSubnet(widget.cidr, n);
        _erro = null;
      } on FormatException catch (e) {
        _partes = const [];
        _erro = e.message;
      }
    });
  }

  @override
  void dispose() {
    _quantidade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.blueGrey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dividir em sub-redes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('quantidade'),
              controller: _quantidade,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _dividir(),
              decoration: const InputDecoration(
                labelText: 'Quantidade de sub-redes',
                hintText: 'Ex.: 4',
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('dividir'),
                onPressed: _dividir,
                child: const Text('Dividir'),
              ),
            ),
            if (_erro != null) ...[
              const SizedBox(height: 12),
              Text(_erro!, style: const TextStyle(color: Color(0xFF991B1B))),
            ],
            for (final parte in _partes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: SelectableText(
                  '${parte.network}/${parte.prefix}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'Hosts: ${parte.firstHost} a ${parte.lastHost} '
                  '(${parte.usableHosts})\nBroadcast: ${parte.broadcast}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

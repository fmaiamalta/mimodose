import 'package:flutter/material.dart';

import '../design/medidas.dart';
import '../design/textos.dart';

/// Botão de voltar e um texto à direita.
class Cabecalho extends StatelessWidget {
  const Cabecalho({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Espaco.e8,
        Espaco.e8,
        Espaco.e20,
        Espaco.e8,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Voltar',
            iconSize: 28,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: Espaco.e12),
          Expanded(
            child: Text(
              texto,
              textAlign: TextAlign.end,
              style: Textos.medicamento,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'carimbo.dart';

/// Uma toma na folha do dia: hora, medicamento, dose e carimbo.
class LinhaToma extends StatelessWidget {
  const LinhaToma({
    super.key,
    required this.hora,
    required this.medicamento,
    required this.dose,
    required this.aoCarimbar,
    this.tomadaAs,
    this.atraso,
    this.proibida = false,
  });

  final String hora;
  final String medicamento;
  final String dose;
  final VoidCallback aoCarimbar;
  final String? tomadaAs;

  /// Texto do atraso, por exemplo "40 min".
  final String? atraso;

  /// O medicamento passou para a lista "Não usar": já não dá para carimbar.
  final bool proibida;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final emAtraso = atraso != null && tomadaAs == null && !proibida;
    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hora, style: Textos.hora),
        const SizedBox(height: Espaco.e4),
        Text(doseUnida(medicamento), style: Textos.medicamento),
        Text(
          doseUnida(dose),
          style: Textos.texto.copyWith(color: c.textoSuave),
        ),
        if (emAtraso)
          Text(
            'Atrasada $atraso',
            style: Textos.textoForte.copyWith(color: c.atrasada),
          ),
      ],
    );
    final Widget quadrado = proibida && tomadaAs == null
        ? const SizedBox(
            width: 116,
            height: 108,
            child: Center(child: Carimbo.naoUsar()),
          )
        : QuadradoCarimbo(
            descricao: '$medicamento, das $hora',
            tomadaAs: tomadaAs,
            atrasada: emAtraso,
            aoTocar: aoCarimbar,
          );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Espaco.e20,
        vertical: Espaco.e20,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.linha, width: 2)),
      ),
      child: textoGrande(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                texto,
                const SizedBox(height: Espaco.e12),
                quadrado,
              ],
            )
          : Row(
              children: [
                Expanded(child: texto),
                const SizedBox(width: Espaco.e12),
                quadrado,
              ],
            ),
    );
  }
}

import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Separador lateral com o nome na vertical, um por caderneta.
class SeparadorLateral extends StatelessWidget {
  const SeparadorLateral({
    super.key,
    required this.nome,
    required this.cor,
    required this.ativo,
    required this.aoTocar,
  });

  final String nome;
  final CorCapa cor;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: ativo,
      child: Padding(
        padding: EdgeInsets.only(right: ativo ? 0 : 6),
        child: Material(
          color: cor.cor,
          borderRadius: Raio.separador,
          child: InkWell(
            onTap: aoTocar,
            borderRadius: Raio.separador,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 128, minWidth: 44),
              child: RotatedBox(
                quarterTurns: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      nome,
                      style: Textos.textoForte.copyWith(color: Tinta.cacau),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Separadores de topo "Em uso" e "Não usar".
class SeparadoresLista extends StatelessWidget {
  const SeparadoresLista({
    super.key,
    required this.naoUsar,
    required this.cor,
    required this.aoMudar,
  });

  /// true quando o separador "Não usar" está aberto.
  final bool naoUsar;
  final CorCapa cor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _separador('Em uso', false)),
        const SizedBox(width: 6),
        Expanded(child: _separador('Não usar', true)),
      ],
    );
  }

  Widget _separador(String nome, bool valor) {
    final ativo = naoUsar == valor;
    final frente = valor ? Tinta.branco : Tinta.cacau;
    return Semantics(
      button: true,
      selected: ativo,
      child: Material(
        color: valor ? Tinta.vermelho : cor.cor,
        borderRadius: Raio.separadorTopo,
        child: InkWell(
          onTap: () => aoMudar(valor),
          borderRadius: Raio.separadorTopo,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: ativo ? 60 : 50),
            child: Padding(
              padding: const EdgeInsets.all(Espaco.e8),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                runAlignment: WrapAlignment.center,
                spacing: Espaco.e8,
                children: [
                  if (valor) Icon(Icons.block, color: frente),
                  Text(
                    nome,
                    textAlign: TextAlign.center,
                    style: (ativo ? Textos.subtitulo : Textos.botao).copyWith(
                      color: frente,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

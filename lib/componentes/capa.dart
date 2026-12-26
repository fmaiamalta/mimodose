import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Capa de uma caderneta. A cor ajuda a encontrar, o nome é que identifica.
class Capa extends StatelessWidget {
  const Capa({
    super.key,
    required this.nome,
    required this.cor,
    required this.animal,
    required this.estado,
    required this.detalhe,
    required this.aoTocar,
    this.atrasada = false,
  });

  final String nome;
  final CorCapa cor;
  final bool animal;
  final String estado;
  final String detalhe;
  final VoidCallback aoTocar;
  final bool atrasada;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: cor.cor,
        borderRadius: Raio.capa,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: Tinta.cacau.withValues(alpha: 0.18),
                  width: 12,
                ),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 20, 20),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Tinta.cacau),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Text(nome, style: Textos.titulo)),
                          const SizedBox(width: Espaco.e12),
                          Icon(
                            iconePerfil(animal: animal),
                            size: 40,
                            color: Tinta.cacau,
                            semanticLabel: animal ? 'Animal' : 'Pessoa',
                          ),
                        ],
                      ),
                      const SizedBox(height: Espaco.e32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            estado,
                            style: atrasada ? Textos.textoForte : Textos.texto,
                          ),
                          if (detalhe.isNotEmpty)
                            Text(doseUnida(detalhe), style: Textos.texto),
                        ],
                      ),
                    ],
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

IconData iconePerfil({required bool animal}) =>
    animal ? Icons.pets : Icons.person_outline;

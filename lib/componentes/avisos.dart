import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Impede que um medicamento da lista "Não usar" seja juntado.
/// Não tem opção para continuar: só escolher outro ou ver a lista.
class Bloqueio extends StatelessWidget {
  const Bloqueio({
    super.key,
    required this.nome,
    required this.medicamento,
    required this.motivo,
    required this.aoEscolherOutro,
    required this.aoVerLista,
  });

  final String nome;
  final String medicamento;
  final String motivo;
  final VoidCallback aoEscolherOutro;
  final VoidCallback aoVerLista;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: Tinta.vermelho,
        borderRadius: Raio.folha,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Tinta.branco),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.block, size: 44, color: Tinta.branco),
                ),
                const SizedBox(height: Espaco.e12),
                Text(
                  '$nome não pode tomar $medicamento',
                  style: Textos.subtitulo,
                ),
                if (motivo.isNotEmpty) ...[
                  const SizedBox(height: Espaco.e8),
                  Text(motivo, style: Textos.texto),
                ],
                const SizedBox(height: Espaco.e20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Tinta.branco,
                    foregroundColor: Tinta.vermelho,
                  ),
                  onPressed: aoEscolherOutro,
                  child: const Text('Escolher outro'),
                ),
                const SizedBox(height: Espaco.e12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Tinta.branco,
                    side: const BorderSide(color: Tinta.branco, width: 2),
                  ),
                  onPressed: aoVerLista,
                  child: const Text('Ver a lista'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Faixa vermelha no topo da folha do dia.
class FaixaNaoUsar extends StatelessWidget {
  const FaixaNaoUsar({super.key, required this.nomes, required this.aoTocar});

  final List<String> nomes;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Tinta.vermelho,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Espaco.e20,
              vertical: 14,
            ),
            child: Row(
              children: [
                const Icon(Icons.block, color: Tinta.branco),
                const SizedBox(width: Espaco.e12),
                Expanded(
                  child: Text(
                    nomes.isEmpty
                        ? 'Lista “Não usar” vazia'
                        : 'Não usar: ${nomes.join(', ')}',
                    style: Textos.textoForte.copyWith(color: Tinta.branco),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso amarelo: atraso de uma toma ou algo por resolver.
class FaixaAviso extends StatelessWidget {
  const FaixaAviso({
    super.key,
    required this.titulo,
    required this.texto,
    this.aoTocar,
  });

  final String titulo;
  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Semantics(
      button: aoTocar != null,
      child: Material(
        color: c.atrasadaFundo,
        borderRadius: Raio.folha,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(Espaco.e20),
            child: Row(
              children: [
                Icon(Icons.schedule, size: 32, color: c.atrasada),
                const SizedBox(width: Espaco.e12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: Textos.textoForte.copyWith(color: c.atrasada),
                      ),
                      Text(
                        doseUnida(texto),
                        style: Textos.texto.copyWith(color: c.atrasada),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

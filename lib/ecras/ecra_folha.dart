import 'package:flutter/material.dart';

import '../componentes/avisos.dart';
import '../componentes/linha_toma.dart';
import '../componentes/separadores.dart';
import '../dados/caderneta.dart';
import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'cabecalho.dart';
import 'com_cadernetas.dart';
import 'ecra_medicamentos.dart';

/// A folha do dia de uma só caderneta.
class EcraFolha extends StatefulWidget {
  const EcraFolha({super.key, required this.cadernetas, required this.inicial});

  final Cadernetas cadernetas;
  final int inicial;

  @override
  State<EcraFolha> createState() => _EcraFolhaState();
}

class _EcraFolhaState extends State<EcraFolha> {
  late int _indice = widget.inicial;

  void _abrirMedicamentos({required bool naoUsar}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EcraMedicamentos(
          cadernetas: widget.cadernetas,
          caderneta: widget.cadernetas.lista[_indice],
          naoUsar: naoUsar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    return Scaffold(
      body: SafeArea(
        child: ComCadernetas(
          cadernetas: widget.cadernetas,
          builder: (context, agora) {
            final caderneta = widget.cadernetas.lista[_indice];
            return Column(
              children: [
                Cabecalho(texto: dataTexto(agora)),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: Espaco.e20),
                      Expanded(
                        child: Material(
                          color: c.folha,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(6),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _folha(context, caderneta, agora),
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          vertical: Espaco.e20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Espaco.e8,
                          children: [
                            for (final (i, x)
                                in widget.cadernetas.lista.indexed)
                              SeparadorLateral(
                                nome: x.nome,
                                cor: x.cor,
                                ativo: i == _indice,
                                aoTocar: () => setState(() => _indice = i),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.e20),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _folha(BuildContext context, Caderneta caderneta, DateTime agora) {
    return ListView(
      key: ValueKey(caderneta),
      padding: EdgeInsets.zero,
      children: [
        Container(
          color: caderneta.cor.cor,
          padding: const EdgeInsets.all(Espaco.e20),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Tinta.cacau),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Espaco.e12,
              children: [
                Semantics(
                  header: true,
                  child: Text(caderneta.nome, style: Textos.titulo),
                ),
                Text(caderneta.especie, style: Textos.texto),
              ],
            ),
          ),
        ),
        FaixaNaoUsar(
          nomes: [for (final p in caderneta.naoUsar) p.nome.toLowerCase()],
          aoTocar: () => _abrirMedicamentos(naoUsar: true),
        ),
        for (final t in caderneta.tomas) _linha(caderneta, t, agora),
        Padding(
          padding: const EdgeInsets.all(Espaco.e20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Espaco.e20,
            children: [
              Text(
                caderneta.tomas.isEmpty
                    ? 'Não há tomas para hoje.'
                    : 'Toca no quadrado para carimbar. '
                          'Toca outra vez para anular.',
                style: Textos.texto.copyWith(color: context.cores.textoSuave),
              ),
              OutlinedButton(
                onPressed: () => _abrirMedicamentos(naoUsar: false),
                child: const Text(
                  'Ver medicamentos',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _linha(Caderneta caderneta, Toma t, DateTime agora) {
    final atraso = caderneta.atraso(t, agora);
    final tomada = t.tomadaEm;
    return LinhaToma(
      hora: horaTexto(t.momento),
      medicamento: t.medicamento.nome,
      dose: t.medicamento.dose,
      tomadaAs: tomada == null ? null : horaTexto(tomada),
      atraso: atraso == null ? null : duracaoTexto(atraso),
      proibida: caderneta.proibido(t.medicamento.nome) != null,
      aoCarimbar: () => widget.cadernetas.alternarToma(t),
    );
  }
}

import 'package:flutter/material.dart';

import '../componentes/carimbo.dart';
import '../componentes/separadores.dart';
import '../dados/caderneta.dart';
import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'cabecalho.dart';
import 'com_cadernetas.dart';
import 'confirmar.dart';
import 'folha_juntar.dart';

/// "Em uso" e "Não usar", dois separadores da mesma caderneta.
class EcraMedicamentos extends StatefulWidget {
  const EcraMedicamentos({
    super.key,
    required this.cadernetas,
    required this.caderneta,
    required this.naoUsar,
  });

  final Cadernetas cadernetas;
  final Caderneta caderneta;
  final bool naoUsar;

  @override
  State<EcraMedicamentos> createState() => _EcraMedicamentosState();
}

class _EcraMedicamentosState extends State<EcraMedicamentos> {
  late bool _naoUsar = widget.naoUsar;

  Future<void> _juntar() async {
    final verLista = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _naoUsar
          ? FolhaJuntarProibido(
              cadernetas: widget.cadernetas,
              caderneta: widget.caderneta,
            )
          : FolhaJuntarMedicamento(
              cadernetas: widget.cadernetas,
              caderneta: widget.caderneta,
            ),
    );
    if (verLista == true && mounted) setState(() => _naoUsar = true);
  }

  Future<void> _retirarMedicamento(Medicamento m) async {
    final sim = await confirmar(
      context,
      titulo: 'Retirar ${doseUnida(m.nome)}?',
      texto: 'Deixa de aparecer na folha do dia. As tomas já feitas ficam.',
      acao: 'Retirar',
    );
    if (sim) widget.cadernetas.retirarMedicamento(m);
  }

  Future<void> _retirarProibido(Proibido p) async {
    final sim = await confirmar(
      context,
      titulo: 'Retirar ${p.nome} de “Não usar”?',
      texto:
          'A app deixa de bloquear este medicamento para '
          '${widget.caderneta.nome}. Confirma primeiro com o médico ou '
          'veterinário.',
      acao: 'Retirar',
    );
    if (sim) widget.cadernetas.retirarProibido(widget.caderneta, p);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final caderneta = widget.caderneta;
    return Scaffold(
      body: SafeArea(
        child: ComCadernetas(
          cadernetas: widget.cadernetas,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Cabecalho(
                texto: '${caderneta.nome}, ${caderneta.especie.toLowerCase()}',
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SeparadoresLista(
                        naoUsar: _naoUsar,
                        cor: caderneta.cor,
                        aoMudar: (v) => setState(() => _naoUsar = v),
                      ),
                      Container(
                        height: 6,
                        color: _naoUsar ? Tinta.vermelho : caderneta.cor.cor,
                      ),
                      Expanded(
                        child: Material(
                          color: c.folha,
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(6),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ListView(
                                  key: ValueKey(_naoUsar),
                                  padding: EdgeInsets.zero,
                                  children: _naoUsar
                                      ? _proibidos(c)
                                      : _emUso(c),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(Espaco.e20),
                                child: FilledButton(
                                  onPressed: _juntar,
                                  child: Text(
                                    _naoUsar
                                        ? 'Juntar à lista'
                                        : 'Juntar medicamento',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _emUso(Cores c) => [
    if (widget.caderneta.emUso.isEmpty) _vazio(c, 'Nenhum medicamento em uso.'),
    for (final m in widget.caderneta.emUso)
      _Linha(
        proibido: widget.caderneta.proibido(m.nome) != null,
        nome: m.nome,
        aoRetirar: () => _retirarMedicamento(m),
        children: [
          Text(doseUnida(m.nome), style: Textos.medicamentoGrande),
          Text(doseUnida(m.dose), style: Textos.texto),
          Text(m.quando, style: Textos.hora.copyWith(fontSize: 26)),
          if (m.nota.isNotEmpty)
            Text(m.nota, style: Textos.texto.copyWith(color: c.textoSuave)),
        ],
      ),
  ];

  List<Widget> _proibidos(Cores c) => [
    if (widget.caderneta.naoUsar.isEmpty)
      _vazio(c, 'Junta aqui o que o médico ou veterinário disse para evitar.'),
    for (final p in widget.caderneta.naoUsar)
      _Linha(
        proibido: true,
        nome: p.nome,
        aoRetirar: () => _retirarProibido(p),
        children: [
          Text(p.nome, style: Textos.medicamentoGrande),
          if (p.motivo.isNotEmpty)
            Text(p.motivo, style: Textos.textoForte.copyWith(color: c.naoUsar)),
          if (p.nota.isNotEmpty)
            Text(p.nota, style: Textos.texto.copyWith(color: c.textoSuave)),
        ],
      ),
  ];

  Widget _vazio(Cores c, String texto) => Padding(
    padding: const EdgeInsets.all(Espaco.e20),
    child: Text(texto, style: Textos.texto.copyWith(color: c.textoSuave)),
  );
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.children,
    required this.proibido,
    required this.nome,
    required this.aoRetirar,
  });

  final List<Widget> children;
  final bool proibido;
  final String nome;
  final VoidCallback aoRetirar;

  @override
  Widget build(BuildContext context) {
    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Espaco.e4,
      children: [
        ...children,
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
            foregroundColor: context.cores.texto,
            textStyle: Textos.textoForte.copyWith(
              decoration: TextDecoration.underline,
            ),
          ),
          onPressed: aoRetirar,
          child: Text('Retirar', semanticsLabel: 'Retirar $nome'),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(Espaco.e20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.cores.linha, width: 2),
        ),
      ),
      child: !proibido
          ? texto
          : textoGrande(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Espaco.e20,
              children: [texto, const Carimbo.naoUsar()],
            )
          : Row(
              children: [
                Expanded(child: texto),
                const SizedBox(width: Espaco.e12),
                const Carimbo.naoUsar(),
              ],
            ),
    );
  }
}

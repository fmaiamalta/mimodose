import 'package:flutter/material.dart';

import '../componentes/campo.dart';
import '../componentes/capa.dart';
import '../dados/caderneta.dart';
import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'folha_inferior.dart';

class FolhaNovaCaderneta extends StatefulWidget {
  const FolhaNovaCaderneta({super.key, required this.cadernetas});

  final Cadernetas cadernetas;

  @override
  State<FolhaNovaCaderneta> createState() => _FolhaNovaCadernetaState();
}

class _FolhaNovaCadernetaState extends State<FolhaNovaCaderneta> {
  final _nome = TextEditingController();
  final _especie = TextEditingController();
  bool _animal = false;
  String? _erroNome, _erroEspecie;

  /// Começa numa cor ainda sem dono, se houver.
  late CorCapa _cor = CorCapa.values.firstWhere(
    (c) => widget.cadernetas.lista.every((x) => x.cor != c),
    orElse: () => CorCapa.azul,
  );

  @override
  void dispose() {
    _nome.dispose();
    _especie.dispose();
    super.dispose();
  }

  void _criar() {
    final nome = _nome.text.trim();
    final especie = _animal ? _especie.text.trim() : 'Pessoa';
    final repetido = widget.cadernetas.lista.any(
      (c) => normalizar(c.nome) == normalizar(nome),
    );
    setState(() {
      _erroNome = nome.isEmpty
          ? 'Escreve o nome.'
          : repetido
          ? 'Já tens uma caderneta com este nome.'
          : null;
      _erroEspecie = especie.isEmpty ? 'Escreve que animal é.' : null;
    });
    if (_erroNome != null || _erroEspecie != null) return;
    widget.cadernetas.juntarCaderneta(
      Caderneta(nome: nome, especie: especie, cor: _cor, animal: _animal),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FolhaInferior(
      children: [
        const Text('Nova caderneta', style: Textos.subtitulo),
        Campo(
          nome: 'Nome',
          controlador: _nome,
          exemplo: 'Ex.: Avó Rosa',
          erro: _erroNome,
        ),
        Row(
          spacing: Espaco.e12,
          children: [
            for (final animal in [false, true])
              Expanded(
                child: _Escolha(
                  nome: animal ? 'Animal' : 'Pessoa',
                  icone: iconePerfil(animal: animal),
                  ativa: _animal == animal,
                  aoTocar: () => setState(() => _animal = animal),
                ),
              ),
          ],
        ),
        if (_animal)
          Campo(
            nome: 'Que animal é',
            controlador: _especie,
            exemplo: 'Ex.: Gata',
            erro: _erroEspecie,
          ),
        const Text('Cor da capa', style: Textos.textoForte),
        Row(
          spacing: Espaco.e12,
          children: [
            for (final cor in CorCapa.values)
              Expanded(
                child: _Escolha(
                  nome: cor.name,
                  cor: cor.cor,
                  ativa: _cor == cor,
                  aoTocar: () => setState(() => _cor = cor),
                ),
              ),
          ],
        ),
        FilledButton(
          onPressed: _criar,
          child: const Text('Criar caderneta', textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// Opção de um grupo. A escolhida tem contorno grosso e um visto.
class _Escolha extends StatelessWidget {
  const _Escolha({
    required this.nome,
    required this.ativa,
    required this.aoTocar,
    this.icone,
    this.cor,
  });

  final String nome;
  final bool ativa;
  final VoidCallback aoTocar;
  final IconData? icone;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final frente = cor == null ? c.texto : Tinta.cacau;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: ativa,
      label: nome,
      excludeSemantics: true,
      onTap: aoTocar,
      child: Material(
        color: cor ?? c.fundo,
        shape: RoundedRectangleBorder(
          borderRadius: Raio.folha,
          side: ativa ? BorderSide(color: c.texto, width: 4) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(Espaco.e8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ativa ? Icons.check : icone, color: frente),
                  if (icone != null)
                    Text(
                      nome,
                      style: Textos.textoForte.copyWith(color: frente),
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

import 'package:flutter/material.dart';

import '../componentes/avisos.dart';
import '../componentes/campo.dart';
import '../dados/caderneta.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Formulário para juntar um medicamento a "Em uso".
/// Fecha com true quando a pessoa quer ver a lista "Não usar".
class FolhaJuntarMedicamento extends StatefulWidget {
  const FolhaJuntarMedicamento({
    super.key,
    required this.cadernetas,
    required this.caderneta,
  });

  final Cadernetas cadernetas;
  final Caderneta caderneta;

  @override
  State<FolhaJuntarMedicamento> createState() => _FolhaJuntarMedicamentoState();
}

class _FolhaJuntarMedicamentoState extends State<FolhaJuntarMedicamento> {
  final _nome = TextEditingController();
  final _dose = TextEditingController();
  final _horas = TextEditingController();
  String? _erroNome, _erroDose, _erroHoras;
  Proibido? _proibido;

  @override
  void dispose() {
    _nome.dispose();
    _dose.dispose();
    _horas.dispose();
    super.dispose();
  }

  void _guardar() {
    final nome = _nome.text.trim();
    final dose = _dose.text.trim();
    // O bloqueio vem primeiro, mesmo com o resto por preencher.
    final proibido = widget.caderneta.proibido(nome);
    if (proibido != null) {
      FocusScope.of(context).unfocus();
      setState(() => _proibido = proibido);
      return;
    }
    final horas = lerHoras(_horas.text);
    setState(() {
      _erroNome = nome.isEmpty ? 'Escreve o nome do medicamento.' : null;
      _erroDose = dose.isEmpty ? 'Escreve a dose indicada.' : null;
      _erroHoras = horas == null
          ? 'Escreve uma hora entre 00:00 e 23:59.'
          : null;
    });
    if (_erroNome != null || _erroDose != null || horas == null) return;
    widget.cadernetas.juntarMedicamento(
      widget.caderneta,
      nome: nome,
      dose: dose,
      horas: horas,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final proibido = _proibido;
    if (proibido != null) {
      return _Folha(
        children: [
          Bloqueio(
            nome: widget.caderneta.nome,
            medicamento: proibido.nome.toLowerCase(),
            motivo: [
              for (final s in [proibido.motivo, proibido.nota])
                if (s.isNotEmpty) '$s.',
            ].join(' '),
            aoEscolherOutro: () => setState(() {
              _nome.clear();
              _proibido = null;
            }),
            aoVerLista: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    }
    return _Folha(
      children: [
        Text('Juntar a ${widget.caderneta.nome}', style: Textos.subtitulo),
        Campo(
          nome: 'Medicamento',
          controlador: _nome,
          exemplo: 'Ex.: Amoxicilina 500 mg',
          ajuda: 'Copia o nome e a dose da caixa.',
          erro: _erroNome,
        ),
        Campo(
          nome: 'Quanto toma',
          controlador: _dose,
          exemplo: 'Ex.: 1 cápsula, depois de comer',
          erro: _erroDose,
        ),
        Campo(
          nome: 'Hora da toma',
          controlador: _horas,
          exemplo: 'Ex.: 08:00, 20:00',
          ajuda: 'Separa várias horas com vírgulas.',
          erro: _erroHoras,
          teclado: TextInputType.datetime,
        ),
        FilledButton(
          onPressed: _guardar,
          child: const Text('Juntar medicamento', textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

/// Formulário para juntar um medicamento a "Não usar".
class FolhaJuntarProibido extends StatefulWidget {
  const FolhaJuntarProibido({
    super.key,
    required this.cadernetas,
    required this.caderneta,
  });

  final Cadernetas cadernetas;
  final Caderneta caderneta;

  @override
  State<FolhaJuntarProibido> createState() => _FolhaJuntarProibidoState();
}

class _FolhaJuntarProibidoState extends State<FolhaJuntarProibido> {
  final _nome = TextEditingController();
  final _motivo = TextEditingController();
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _motivo.dispose();
    super.dispose();
  }

  void _guardar() {
    final nome = _nome.text.trim();
    if (nome.isEmpty) {
      setState(() => _erro = 'Escreve o nome do medicamento.');
      return;
    }
    widget.cadernetas.juntarProibido(
      widget.caderneta,
      Proibido(nome: nome, motivo: _motivo.text.trim()),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => _Folha(
    children: [
      Text('${widget.caderneta.nome}: não usar', style: Textos.subtitulo),
      Campo(
        nome: 'Medicamento',
        controlador: _nome,
        exemplo: 'Ex.: Ibuprofeno',
        ajuda: 'Só o nome, sem a dose.',
        erro: _erro,
      ),
      Campo(nome: 'Motivo', controlador: _motivo, exemplo: 'Ex.: Alergia'),
      FilledButton(
        onPressed: _guardar,
        child: const Text('Juntar à lista', textAlign: TextAlign.center),
      ),
    ],
  );
}

class _Folha extends StatelessWidget {
  const _Folha({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Espaco.e20,
      Espaco.e32,
      Espaco.e20,
      Espaco.e20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Espaco.e20,
      children: children,
    ),
  );
}

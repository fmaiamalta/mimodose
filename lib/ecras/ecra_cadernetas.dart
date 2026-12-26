import 'package:flutter/material.dart';

import '../componentes/avisos.dart';
import '../componentes/capa.dart';
import '../dados/avisos.dart';
import '../dados/caderneta.dart';
import '../dados/exemplo.dart';
import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'com_cadernetas.dart';
import 'ecra_folha.dart';
import 'folha_nova_caderneta.dart';

class EcraCadernetas extends StatelessWidget {
  const EcraCadernetas({
    super.key,
    required this.cadernetas,
    required this.gestor,
  });

  final Cadernetas cadernetas;
  final GestorAvisos gestor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ComCadernetas(
          cadernetas: cadernetas,
          builder: (context, agora) => ListView(
            padding: const EdgeInsets.all(Espaco.e20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: const Text('Cadernetas', style: Textos.titulo),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Nova caderneta',
                    iconSize: 28,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    style: IconButton.styleFrom(
                      foregroundColor: context.cores.texto,
                      shape: const RoundedRectangleBorder(
                        borderRadius: Raio.folha,
                      ),
                      side: BorderSide(color: context.cores.texto, width: 2),
                    ),
                    onPressed: () => _nova(context),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.e20),
              if (cadernetas.lista.isEmpty) ..._vazio(context, agora),
              ListenableBuilder(
                listenable: gestor,
                builder: (context, _) => _avisos(),
              ),
              for (final (i, c) in cadernetas.lista.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espaco.e12),
                  child: _capa(context, c, i, agora),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Só aparece se houver tomas para avisar e algo por resolver.
  Widget _avisos() {
    final comHoras = cadernetas.lista.any(
      (c) => c.emUso.any((m) => m.horas.isNotEmpty),
    );
    final texto = switch (gestor.estado) {
      EstadoAvisos.aVerificar || EstadoAvisos.ligados => null,
      EstadoAvisos.desligados => (
        'Avisos desligados',
        'Toca para receberes um aviso à hora de cada toma.',
      ),
      EstadoAvisos.aproximados => (
        'Os avisos podem chegar tarde',
        'Toca e autoriza “Alarmes e lembretes”.',
      ),
      EstadoAvisos.falhou => (
        'Não consegui marcar os avisos',
        'Toca para tentar outra vez.',
      ),
    };
    if (!comHoras || texto == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Espaco.e12),
      child: FaixaAviso(
        titulo: texto.$1,
        texto: texto.$2,
        aoTocar: gestor.ligar,
      ),
    );
  }

  void _nova(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => FolhaNovaCaderneta(cadernetas: cadernetas),
  );

  List<Widget> _vazio(BuildContext context, DateTime agora) => [
    const Text(
      'Cria uma caderneta para cada pessoa ou animal. Lá dentro ficam os '
      'medicamentos, as horas e o que não se pode usar.',
      style: Textos.texto,
    ),
    const SizedBox(height: Espaco.e20),
    FilledButton(
      onPressed: () => _nova(context),
      child: const Text('Criar caderneta', textAlign: TextAlign.center),
    ),
    const SizedBox(height: Espaco.e12),
    OutlinedButton(
      onPressed: () => cadernetas.juntarVarias(cadernetasDeExemplo(agora)),
      child: const Text(
        'Experimentar com exemplos',
        textAlign: TextAlign.center,
      ),
    ),
  ];

  Widget _capa(BuildContext context, Caderneta c, int indice, DateTime agora) {
    final toma = c.seguinte(agora);
    final atraso = toma == null ? null : c.atraso(toma, agora);
    final hora = toma == null ? '' : horaTexto(toma.momento);
    return Capa(
      nome: c.nome,
      cor: c.cor,
      animal: c.animal,
      atrasada: atraso != null,
      estado: toma == null
          ? 'Nada por tomar hoje'
          : atraso != null
          ? 'Atrasada ${duracaoTexto(atraso)}'
          : 'A seguir às $hora',
      detalhe: toma == null
          ? ''
          : atraso != null
          ? '${toma.medicamento.nome}, das $hora'
          : toma.medicamento.nome,
      aoTocar: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EcraFolha(cadernetas: cadernetas, inicial: indice),
        ),
      ),
    );
  }
}

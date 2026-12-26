import 'package:flutter/material.dart';

import '../componentes/capa.dart';
import '../dados/caderneta.dart';
import '../design/medidas.dart';
import '../design/textos.dart';
import 'com_cadernetas.dart';
import 'ecra_folha.dart';

class EcraCadernetas extends StatelessWidget {
  const EcraCadernetas({super.key, required this.cadernetas});

  final Cadernetas cadernetas;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ComCadernetas(
          cadernetas: cadernetas,
          builder: (context, agora) => ListView(
            padding: const EdgeInsets.all(Espaco.e20),
            children: [
              Semantics(
                header: true,
                child: const Text('Cadernetas', style: Textos.titulo),
              ),
              const SizedBox(height: Espaco.e20),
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

  Widget _capa(BuildContext context, Caderneta c, int indice, DateTime agora) {
    final toma = c.seguinte;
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

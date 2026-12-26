import 'dart:async';

import 'package:flutter/material.dart';

import '../dados/caderneta.dart';
import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Reconstrói quando os dados mudam e a cada 30 segundos, para o atraso
/// estar sempre certo.
class ComCadernetas extends StatefulWidget {
  const ComCadernetas({
    super.key,
    required this.cadernetas,
    required this.builder,
  });

  final Cadernetas cadernetas;
  final Widget Function(BuildContext context, DateTime agora) builder;

  @override
  State<ComCadernetas> createState() => _ComCadernetasState();
}

class _ComCadernetasState extends State<ComCadernetas> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.cadernetas,
    builder: (context, _) {
      final conteudo = widget.builder(context, widget.cadernetas.relogio());
      if (!widget.cadernetas.falhouGuardar) return conteudo;
      return Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Material(
              color: Tinta.vermelho,
              child: InkWell(
                onTap: widget.cadernetas.tentarGuardar,
                child: Padding(
                  padding: const EdgeInsets.all(Espaco.e20),
                  child: Text(
                    'A última alteração não ficou guardada. '
                    'Toca para tentar outra vez.',
                    style: Textos.textoForte.copyWith(color: Tinta.branco),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: conteudo),
        ],
      );
    },
  );
}

import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Pergunta antes de apagar. Devolve true só se a pessoa confirmar.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String acao,
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: context.cores.folha,
      shape: const RoundedRectangleBorder(borderRadius: Raio.folha),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Espaco.e12,
          children: [
            Text(titulo, style: Textos.subtitulo),
            Text(texto, style: Textos.texto),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Tinta.vermelho,
                foregroundColor: Tinta.branco,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(acao, textAlign: TextAlign.center),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );
  return resposta ?? false;
}

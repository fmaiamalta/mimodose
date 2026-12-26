import 'package:flutter/material.dart';

import '../design/medidas.dart';
import '../design/textos.dart';

/// Campo com o nome sempre visível por cima.
class Campo extends StatelessWidget {
  const Campo({
    super.key,
    required this.nome,
    this.controlador,
    this.exemplo,
    this.ajuda,
    this.erro,
    this.teclado,
  });

  final String nome;
  final TextEditingController? controlador;
  final String? exemplo;
  final String? ajuda;
  final String? erro;
  final TextInputType? teclado;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(nome, style: Textos.textoForte)),
        const SizedBox(height: Espaco.e8),
        Semantics(
          label: nome,
          child: TextField(
            controller: controlador,
            keyboardType: teclado,
            style: Textos.texto.copyWith(fontSize: 18),
            decoration: InputDecoration(
              hintText: exemplo,
              helperText: ajuda,
              errorText: erro,
            ),
          ),
        ),
      ],
    );
  }
}

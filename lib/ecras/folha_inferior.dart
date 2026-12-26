import 'package:flutter/material.dart';

import '../design/medidas.dart';

/// Conteúdo de um formulário que sobe do fundo do ecrã.
class FolhaInferior extends StatelessWidget {
  const FolhaInferior({super.key, required this.children});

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

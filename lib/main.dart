import 'package:flutter/material.dart';

import 'dados/caderneta.dart';
import 'dados/exemplo.dart';
import 'design/tema.dart';
import 'ecras/ecra_cadernetas.dart';

void main() => runApp(MimodoseApp(cadernetas: cadernetasDeExemplo()));

class MimodoseApp extends StatelessWidget {
  const MimodoseApp({super.key, required this.cadernetas});

  final Cadernetas cadernetas;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mimodose',
      debugShowCheckedModeBanner: false,
      theme: Tema.claro,
      darkTheme: Tema.escuro,
      home: EcraCadernetas(cadernetas: cadernetas),
    );
  }
}

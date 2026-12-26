import 'package:flutter/widgets.dart';

abstract final class Espaco {
  static const e4 = 4.0;
  static const e8 = 8.0;
  static const e12 = 12.0;
  static const e20 = 20.0;
  static const e32 = 32.0;
  static const e48 = 48.0;
}

abstract final class Raio {
  /// Folhas, botões e campos.
  static const folha = BorderRadius.all(Radius.circular(6));

  /// Capas, com a lombada à esquerda.
  static const capa = BorderRadius.horizontal(
    left: Radius.circular(6),
    right: Radius.circular(18),
  );

  /// Separadores laterais.
  static const separador = BorderRadius.horizontal(right: Radius.circular(12));

  /// Separadores de topo.
  static const separadorTopo = BorderRadius.vertical(top: Radius.circular(12));
}

/// Acima desta escala o carimbo passa para baixo do texto.
const escalaTextoGrande = 1.3;

bool textoGrande(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) / 16 > escalaTextoGrande;

import 'package:flutter/widgets.dart';

/// Estilos de texto, sem cor: herdam a do sítio onde estão.
/// Nada fica abaixo de 16.
abstract final class Textos {
  static const familia = 'Archivo';
  static const familiaEstreita = 'ArchivoNarrow';

  static const titulo = TextStyle(
    fontFamily: familia,
    fontSize: 34,
    height: 37 / 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.68,
  );
  static const subtitulo = TextStyle(
    fontFamily: familia,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w800,
  );
  static const hora = TextStyle(
    fontFamily: familiaEstreita,
    fontSize: 34,
    height: 37 / 34,
    fontWeight: FontWeight.w700,
  );
  static const medicamento = TextStyle(
    fontFamily: familia,
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w700,
  );
  static const medicamentoGrande = TextStyle(
    fontFamily: familia,
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w700,
  );
  static const texto = TextStyle(
    fontFamily: familia,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w400,
  );
  static const textoForte = TextStyle(
    fontFamily: familia,
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w700,
  );
  static const botao = TextStyle(
    fontFamily: familia,
    fontSize: 18,
    height: 22 / 18,
    fontWeight: FontWeight.w700,
  );
  static const carimbo = TextStyle(
    fontFamily: familiaEstreita,
    fontSize: 18,
    height: 1.1,
    fontWeight: FontWeight.w700,
  );
  static const carimboGrande = TextStyle(
    fontFamily: familiaEstreita,
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w700,
  );
}

final _doseEUnidade = RegExp(
  r'(\d) +(mg|g|mcg|µg|ml|mL|l|L|UI|%|gotas?|comprimidos?|cápsulas?)(?![\p{L}])',
  unicode: true,
);

/// Troca o espaço entre número e unidade por um que não quebra a linha.
/// "500 mg" nunca aparece partido em "500" e "mg".
String doseUnida(String texto) =>
    texto.replaceAllMapped(_doseEUnidade, (m) => '${m[1]}\u00A0${m[2]}');

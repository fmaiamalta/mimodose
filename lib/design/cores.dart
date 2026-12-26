import 'package:flutter/material.dart';

/// Cores fixas, iguais nos dois temas.
abstract final class Tinta {
  static const cacau = Color(0xFF3A1F14);
  static const branco = Color(0xFFFFFFFF);

  /// Reservado para "não usar" e erros. Nunca é cor de capa.
  static const vermelho = Color(0xFFB3261E);
}

/// Cores de capa. O texto por cima é sempre [Tinta.cacau].
enum CorCapa {
  azul(Color(0xFF8CC3F2)),
  areia(Color(0xFFE9D7B8)),
  laranja(Color(0xFFF08A5D));

  const CorCapa(this.cor);
  final Color cor;
}

/// Cores que mudam entre o tema claro e o escuro.
/// Lê-as com `context.cores`.
@immutable
class Cores extends ThemeExtension<Cores> {
  const Cores({
    required this.fundo,
    required this.folha,
    required this.texto,
    required this.textoSuave,
    required this.linha,
    required this.carimbo,
    required this.naoUsar,
    required this.erroFundo,
    required this.atrasada,
    required this.atrasadaFundo,
    required this.acao,
    required this.acaoTexto,
    required this.inativo,
  });

  final Color fundo;
  final Color folha;
  final Color texto;
  final Color textoSuave;
  final Color linha;

  /// Só para o carimbo "tomada".
  final Color carimbo;

  /// Texto e contornos de "não usar" em cima da folha.
  final Color naoUsar;
  final Color erroFundo;
  final Color atrasada;
  final Color atrasadaFundo;
  final Color acao;
  final Color acaoTexto;
  final Color inativo;

  static const claro = Cores(
    fundo: Color(0xFFDCEBFA),
    folha: Color(0xFFFFFFFF),
    texto: Tinta.cacau,
    textoSuave: Color(0xFF6B5147),
    linha: Tinta.cacau,
    carimbo: Color(0xFF1F3FBF),
    naoUsar: Tinta.vermelho,
    erroFundo: Color(0xFFFDE7E4),
    atrasada: Color(0xFF7A4900),
    atrasadaFundo: Color(0xFFFFEBC2),
    acao: Tinta.cacau,
    acaoTexto: Tinta.branco,
    inativo: Color(0xFFEFE8E4),
  );

  static const escuro = Cores(
    fundo: Color(0xFF1E110B),
    folha: Color(0xFF33211A),
    texto: Tinta.branco,
    textoSuave: Color(0xFFD9C8BF),
    linha: Color(0xFF7A6257),
    carimbo: Color(0xFFAFC1FF),
    naoUsar: Color(0xFFFFB4AB),
    erroFundo: Color(0xFF4A1F1A),
    atrasada: Color(0xFFFFD27A),
    atrasadaFundo: Color(0xFF4A3510),
    acao: Tinta.branco,
    acaoTexto: Tinta.cacau,
    inativo: Color(0xFF4A372F),
  );

  @override
  Cores copyWith() => this;

  @override
  Cores lerp(Cores? outro, double t) {
    if (outro == null) return this;
    Color m(Color a, Color b) => Color.lerp(a, b, t)!;
    return Cores(
      fundo: m(fundo, outro.fundo),
      folha: m(folha, outro.folha),
      texto: m(texto, outro.texto),
      textoSuave: m(textoSuave, outro.textoSuave),
      linha: m(linha, outro.linha),
      carimbo: m(carimbo, outro.carimbo),
      naoUsar: m(naoUsar, outro.naoUsar),
      erroFundo: m(erroFundo, outro.erroFundo),
      atrasada: m(atrasada, outro.atrasada),
      atrasadaFundo: m(atrasadaFundo, outro.atrasadaFundo),
      acao: m(acao, outro.acao),
      acaoTexto: m(acaoTexto, outro.acaoTexto),
      inativo: m(inativo, outro.inativo),
    );
  }
}

extension CoresDoContexto on BuildContext {
  Cores get cores => Theme.of(this).extension<Cores>()!;
}

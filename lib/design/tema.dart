import 'package:flutter/material.dart';

import 'cores.dart';
import 'medidas.dart';
import 'textos.dart';

abstract final class Tema {
  static final claro = _criar(Brightness.light, Cores.claro);
  static final escuro = _criar(Brightness.dark, Cores.escuro);

  static ThemeData _criar(Brightness brilho, Cores c) {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: Tinta.cacau,
          brightness: brilho,
        ).copyWith(
          primary: c.acao,
          onPrimary: c.acaoTexto,
          surface: c.folha,
          onSurface: c.texto,
          onSurfaceVariant: c.textoSuave,
          error: c.naoUsar,
          onError: c.folha,
          outline: c.linha,
        );
    UnderlineInputBorder borda(Color cor) => UnderlineInputBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
      borderSide: BorderSide(color: cor, width: 3),
    );
    const formaBotao = RoundedRectangleBorder(borderRadius: Raio.folha);
    const margemBotao = EdgeInsets.symmetric(horizontal: 24, vertical: 14);

    return ThemeData(
      brightness: brilho,
      colorScheme: esquema,
      scaffoldBackgroundColor: c.fundo,
      fontFamily: Textos.familia,
      extensions: [c],
      textTheme: const TextTheme(
        headlineLarge: Textos.titulo,
        headlineSmall: Textos.subtitulo,
        titleLarge: Textos.medicamentoGrande,
        titleMedium: Textos.medicamento,
        bodyLarge: Textos.texto,
        bodyMedium: Textos.texto,
        bodySmall: Textos.texto,
        labelLarge: Textos.botao,
      ).apply(bodyColor: c.texto, displayColor: c.texto),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: margemBotao,
          shape: formaBotao,
          textStyle: Textos.botao,
          backgroundColor: c.acao,
          foregroundColor: c.acaoTexto,
          disabledBackgroundColor: c.inativo,
          disabledForegroundColor: c.textoSuave,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: margemBotao,
          shape: formaBotao,
          textStyle: Textos.botao,
          foregroundColor: c.texto,
          side: BorderSide(color: c.texto, width: 2),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (e) => e.contains(WidgetState.error) ? c.erroFundo : c.fundo,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: Textos.texto.copyWith(color: c.textoSuave),
        helperStyle: Textos.texto.copyWith(color: c.textoSuave),
        errorStyle: Textos.texto.copyWith(color: c.naoUsar),
        helperMaxLines: 4,
        errorMaxLines: 4,
        enabledBorder: borda(c.texto),
        focusedBorder: borda(c.carimbo),
        errorBorder: borda(c.naoUsar),
        focusedErrorBorder: borda(c.naoUsar),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.folha,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
    );
  }
}

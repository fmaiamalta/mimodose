import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'caderneta.dart';

/// Guarda as cadernetas no telemóvel, num só texto JSON.
class Armazem {
  Armazem([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const chave = 'cadernetas';
  static const versao = 1;

  final SharedPreferencesAsync _prefs;

  /// Lança um erro se os dados existirem mas não se conseguirem ler. Quem
  /// chama não pode continuar com uma lista vazia: apagava o que lá está.
  Future<List<Caderneta>> ler() async {
    final texto = await _prefs.getString(chave);
    if (texto == null) return [];
    final j = jsonDecode(texto) as Map<String, dynamic>;
    if (j['versao'] != versao) {
      throw FormatException('Versão de dados desconhecida', j['versao']);
    }
    return [
      for (final c in j['cadernetas'] as List)
        Caderneta.deJson(c as Map<String, dynamic>),
    ];
  }

  Future<void> escrever(List<Caderneta> lista) => _prefs.setString(
    chave,
    jsonEncode({
      'versao': versao,
      'cadernetas': [for (final c in lista) c.paraJson()],
    }),
  );
}

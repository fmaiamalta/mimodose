import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mimodose/design/cores.dart';
import 'package:mimodose/design/textos.dart';

double contraste(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

void main() {
  for (final (tema, c) in [('claro', Cores.claro), ('escuro', Cores.escuro)]) {
    test('tema $tema: todo o texto tem contraste de 4,5 ou mais', () {
      final pares = {
        'texto/fundo': (c.texto, c.fundo),
        'texto/folha': (c.texto, c.folha),
        'texto/erro': (c.texto, c.erroFundo),
        'suave/fundo': (c.textoSuave, c.fundo),
        'suave/folha': (c.textoSuave, c.folha),
        'suave/inativo': (c.textoSuave, c.inativo),
        'carimbo/folha': (c.carimbo, c.folha),
        'naoUsar/folha': (c.naoUsar, c.folha),
        'atrasada/folha': (c.atrasada, c.folha),
        'atrasada/aviso': (c.atrasada, c.atrasadaFundo),
        'acao': (c.acaoTexto, c.acao),
      };
      pares.forEach((nome, p) {
        expect(contraste(p.$1, p.$2), greaterThanOrEqualTo(4.5), reason: nome);
      });
    });
  }

  test('o texto lê-se em todas as capas e no vermelho', () {
    for (final capa in CorCapa.values) {
      expect(contraste(Tinta.cacau, capa.cor), greaterThanOrEqualTo(4.5));
    }
    expect(contraste(Tinta.branco, Tinta.vermelho), greaterThanOrEqualTo(4.5));
  });

  test('a dose nunca se separa da unidade', () {
    expect(doseUnida('Amoxicilina 500 mg'), 'Amoxicilina 500\u00A0mg');
    expect(doseUnida('1 cápsula, depois'), '1\u00A0cápsula, depois');
    expect(doseUnida('3 meses'), '3 meses');
  });
}

import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../design/cores.dart';
import '../design/medidas.dart';
import '../design/textos.dart';

/// Marca de tinta com duas linhas, ligeiramente rodada.
class Carimbo extends StatelessWidget {
  const Carimbo.tomada(String hora, {super.key})
    : _cima = 'TOMADA',
      _baixo = hora,
      _proibido = false;

  const Carimbo.naoUsar({super.key})
    : _cima = 'NÃO',
      _baixo = 'USAR',
      _proibido = true;

  final String _cima;
  final String _baixo;
  final bool _proibido;

  @override
  Widget build(BuildContext context) {
    final cor = _proibido ? context.cores.naoUsar : context.cores.carimbo;
    return Transform.rotate(
      angle: _proibido ? 0.087 : -0.105,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: cor, width: 3),
          borderRadius: Raio.folha,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_cima, style: Textos.carimbo.copyWith(color: cor)),
              Text(_baixo, style: Textos.carimboGrande.copyWith(color: cor)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quadrado onde se carimba. Um toque carimba, outro anula.
class QuadradoCarimbo extends StatelessWidget {
  const QuadradoCarimbo({
    super.key,
    required this.descricao,
    required this.aoTocar,
    this.tomadaAs,
    this.atrasada = false,
  });

  /// O que o leitor de ecrã lê, por exemplo "Vitamina D, das 20:00".
  final String descricao;
  final VoidCallback aoTocar;

  /// Hora real da toma, ou null se ainda está por tomar.
  final String? tomadaAs;
  final bool atrasada;

  @override
  Widget build(BuildContext context) {
    final c = context.cores;
    final hora = tomadaAs;
    final emAtraso = atrasada && hora == null;
    return Semantics(
      container: true,
      button: true,
      label: hora == null
          ? 'Carimbar $descricao'
          : '$descricao, tomada às $hora. Toca para anular',
      onTap: aoTocar,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: aoTocar,
          borderRadius: Raio.folha,
          child: CustomPaint(
            painter: _Contorno(
              cor: emAtraso ? c.atrasada : c.textoSuave,
              cheio: emAtraso,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 116, minHeight: 108),
              child: Padding(
                padding: const EdgeInsets.all(Espaco.e8),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: hora == null
                      ? Text(
                          'Carimbar',
                          style: Textos.textoForte.copyWith(color: c.texto),
                        )
                      : Carimbo.tomada(hora),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Contorno extends CustomPainter {
  const _Contorno({required this.cor, required this.cheio});

  final Color cor;
  final bool cheio;

  @override
  void paint(Canvas canvas, Size size) {
    final largura = cheio ? 4.0 : 2.0;
    final tinta = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura;
    final caminho = Path()
      ..addRRect(Raio.folha.toRRect((Offset.zero & size).deflate(largura / 2)));
    if (cheio) {
      canvas.drawPath(caminho, tinta);
      return;
    }
    for (final PathMetric m in caminho.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), tinta);
      }
    }
  }

  @override
  bool shouldRepaint(_Contorno antigo) =>
      antigo.cor != cor || antigo.cheio != cheio;
}

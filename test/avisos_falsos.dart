import 'package:mimodose/dados/avisos.dart';
import 'package:mimodose/dados/plano_avisos.dart';

class AvisosFalsos implements Avisos {
  AvisosFalsos({this.atual = EstadoAvisos.ligados, this.abertura});

  EstadoAvisos atual;
  final String? abertura;
  bool falha = false;
  PlanoAvisos? plano;
  void Function(String)? tocar;

  @override
  Future<String?> iniciar(void Function(String caderneta) aoTocar) async {
    tocar = aoTocar;
    return abertura;
  }

  @override
  Future<EstadoAvisos> estado() async => atual;

  @override
  Future<void> pedir(EstadoAvisos atual) async =>
      this.atual = EstadoAvisos.ligados;

  @override
  Future<void> marcar(PlanoAvisos plano) async {
    if (falha) throw Exception('recusado');
    this.plano = plano;
  }
}

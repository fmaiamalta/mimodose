import 'package:flutter_test/flutter_test.dart';
import 'package:mimodose/dados/avisos.dart';
import 'package:mimodose/dados/caderneta.dart';
import 'package:mimodose/dados/exemplo.dart';
import 'package:mimodose/dados/plano_avisos.dart';

import 'avisos_falsos.dart';

void main() {
  final agora = DateTime(2026, 12, 26, 9, 40);
  late Cadernetas dados;
  Caderneta de(String nome) => dados.lista.firstWhere((c) => c.nome == nome);
  PlanoAvisos plano() => planearAvisos(dados.lista, agora);
  List<Aviso> doDia(int dia) => [
    for (final a in plano().marcar)
      if (a.caderneta != null && a.momento.day == dia) a,
  ];
  setUp(
    () => dados = Cadernetas(cadernetasDeExemplo(agora), relogio: () => agora),
  );

  test('marca só o que falta hoje, por ordem', () {
    expect(doDia(26).map((a) => a.titulo).toSet(), {
      'João, 16:00',
      'Avó Rosa, 20:00',
      'Mimi, 20:00',
    });
    expect(
      doDia(26).first.texto,
      'Amoxicilina 500 mg: 1 cápsula, depois de comer',
    );
    expect(doDia(27).first.titulo, 'João, 00:00');
  });

  test('carimbar antes da hora cancela só o aviso desse dia', () {
    final c = de('Avó Rosa');
    final antes = doDia(26).firstWhere((a) => a.caderneta == 'Avó Rosa');
    dados.alternarToma(c, c.tomas(agora).last);
    expect(doDia(26).map((a) => a.caderneta), isNot(contains('Avó Rosa')));
    expect(doDia(27).map((a) => a.titulo), contains('Avó Rosa, 20:00'));
    expect(plano().limpar, contains(antes.id));
  });

  test('não avisa de medicamentos proibidos nem retirados', () {
    dados.juntarProibido(de('João'), const Proibido(nome: 'Amoxicilina'));
    dados.retirarMedicamento(de('Mimi').emUso.first);
    expect(plano().marcar.map((a) => a.caderneta).toSet(), {'Avó Rosa', null});
  });

  test('junta num só aviso o que é à mesma hora', () {
    dados.juntarMedicamento(
      de('Avó Rosa'),
      nome: 'Ferro',
      dose: '1 comprimido',
      horas: [(20, 0)],
    );
    final a = doDia(26).where((a) => a.caderneta == 'Avó Rosa').single;
    expect(a.texto.split('\n'), hasLength(2));
  });

  test('respeita o limite e o último pede para abrir a app', () {
    dados.juntarMedicamento(
      de('João'),
      nome: 'Gotas',
      dose: '1',
      horas: [for (var h = 0; h < 24; h++) (h, 30)],
    );
    final marcar = plano().marcar;
    expect(marcar, hasLength(maximoAvisos));
    expect(marcar.last.titulo, 'Abre a mimodose');
    expect(marcar.last.momento.isAfter(marcar[58].momento), isTrue);
    expect(marcar.map((a) => a.id).toSet(), hasLength(maximoAvisos));
    expect(marcar.every((a) => a.id >= 0 && a.id < 1 << 31), isTrue);
    expect(marcar.every((a) => a.momento.isAfter(agora)), isTrue);
  });

  test('sem tomas não marca nada', () {
    expect(planearAvisos([], agora).marcar, isEmpty);
  });

  test('depois da meia-noite não perde os avisos da manhã', () {
    final p = planearAvisos(dados.lista, DateTime(2026, 12, 27, 0, 30));
    expect(p.marcar.first.momento, DateTime(2026, 12, 27, 8));
  });

  test('o gestor segue as alterações e assinala falhas', () async {
    final falsos = AvisosFalsos();
    final g = GestorAvisos(dados, falsos);
    await g.atualizar();
    expect(g.estado, EstadoAvisos.ligados);
    final n = falsos.plano!.marcar.length;
    dados.apagarCaderneta(de('João'));
    await g.atualizar();
    expect(falsos.plano!.marcar.length, lessThan(n));
    falsos.falha = true;
    await g.atualizar();
    expect(g.estado, EstadoAvisos.falhou);
    g.dispose();
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mimodose/dados/caderneta.dart';
import 'package:mimodose/dados/exemplo.dart';

void main() {
  final agora = DateTime(2026, 12, 26, 9, 40);
  late Cadernetas dados;
  Caderneta de(String nome) => dados.lista.firstWhere((c) => c.nome == nome);
  setUp(
    () => dados = Cadernetas(cadernetasDeExemplo(agora), relogio: () => agora),
  );

  test('bloqueia com dose, maiúsculas, acentos e espaços a mais', () {
    final mimi = de('Mimi');
    expect(mimi.proibido('Paracetamol 500 mg')?.nome, 'Paracetamol');
    expect(mimi.proibido('  PARACETAMÓL ')?.nome, 'Paracetamol');
    expect(mimi.proibido('Vitamina D'), isNull);
    expect(mimi.proibido(''), isNull);
  });

  test('a lista de um não bloqueia outro', () {
    expect(de('Avó Rosa').proibido('Paracetamol'), isNull);
  });

  test('os dados recusam um proibido, mesmo sem passar pelo ecrã', () {
    expect(
      () => dados.juntarMedicamento(
        de('Mimi'),
        nome: 'Paracetamol',
        dose: '1',
        horas: [(10, 0)],
      ),
      throwsStateError,
    );
    expect(de('Mimi').emUso, hasLength(2));
  });

  test('atraso só conta depois da tolerância e pára ao carimbar', () {
    final c = de('Avó Rosa');
    Toma t() => c.tomas(agora).first;
    expect(c.atraso(t(), DateTime(2026, 12, 26, 9, 15)), isNull);
    expect(c.atraso(t(), agora), const Duration(minutes: 40));
    dados.alternarToma(c, t());
    expect(t().tomadaEm, agora);
    expect(c.atraso(t(), agora), isNull);
    dados.alternarToma(c, t());
    expect(t().tomadaEm, isNull);
  });

  test('horas já passadas não aparecem como atrasadas', () {
    final c = de('Avó Rosa');
    dados.juntarMedicamento(
      c,
      nome: 'Ferro',
      dose: '1 comprimido',
      horas: [(18, 0), (8, 0)],
    );
    expect(c.emUso.last.quando, '08:00 e 18:00');
    expect(
      [for (final t in c.tomas(agora)) horaTexto(t.momento)],
      ['09:00', '18:00', '20:00'],
    );
  });

  test('no dia seguinte a folha volta limpa e com todas as horas', () {
    final c = de('Avó Rosa');
    dados.juntarMedicamento(
      c,
      nome: 'Ferro',
      dose: '1 comprimido',
      horas: [(8, 0)],
    );
    dados.alternarToma(c, c.tomas(agora).first);
    final amanha = c.tomas(DateTime(2026, 12, 27, 7));
    expect(
      [for (final t in amanha) horaTexto(t.momento)],
      ['08:00', '09:00', '20:00'],
    );
    expect(amanha.every((t) => t.tomadaEm == null), isTrue);
  });

  test('a toma da meia-noite fica na folha até às 04:00', () {
    final joao = de('João');
    final tarde = DateTime(2026, 12, 27, 0, 30);
    final t = joao.tomas(tarde).last;
    expect(t.momento, DateTime(2026, 12, 27));
    expect(joao.atraso(t, tarde), const Duration(minutes: 30));
    expect(diaDaFolha(tarde), DateTime(2026, 12, 26));
    expect(joao.tomas(DateTime(2026, 12, 27, 4)).last.momento.day, 28);
  });

  test('retirar esconde as tomas por fazer e mantém as feitas', () {
    final joao = de('João');
    dados.retirarMedicamento(joao.emUso.single);
    expect(joao.emUso, isEmpty);
    expect(joao.tomas(agora).map((t) => horaTexto(t.momento)), ['08:00']);
    expect(joao.tomas(DateTime(2026, 12, 27, 9)), isEmpty);
  });

  test(
    'a falha ao gravar fica assinalada até uma escrita correr bem',
    () async {
      var falha = true;
      final d = Cadernetas(
        [],
        guardar: (_) async => falha ? throw Exception('cheio') : null,
      );
      d.juntarVarias(cadernetasDeExemplo(agora));
      await d.guardado;
      expect(d.falhouGuardar, isTrue);
      falha = false;
      d.tentarGuardar();
      await d.guardado;
      expect(d.falhouGuardar, isFalse);
    },
  );

  test('lê horas e recusa as que não existem', () {
    expect(lerHoras('8:00, 20:30'), [(8, 0), (20, 30)]);
    expect(lerHoras('08:00 e 20:00'), [(8, 0), (20, 0)]);
    for (final mau in ['', '25:00', '12:60', '8', 'manhã', '08:00,']) {
      expect(lerHoras(mau), isNull, reason: mau);
    }
  });

  test('escreve durações', () {
    expect(duracaoTexto(const Duration(minutes: 40)), '40 min');
    expect(duracaoTexto(const Duration(minutes: 120)), '2 h');
    expect(duracaoTexto(const Duration(minutes: 125)), '2 h 05 min');
  });
}

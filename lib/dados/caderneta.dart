import 'package:flutter/foundation.dart';

import '../design/cores.dart';

typedef Relogio = DateTime Function();

/// Só avisa de atraso passados estes minutos.
const toleranciaAtraso = Duration(minutes: 15);

class Medicamento {
  const Medicamento({
    required this.nome,
    required this.dose,
    required this.quando,
    this.nota = '',
  });

  final String nome;
  final String dose;

  /// Texto para a lista, por exemplo "08:00 e 20:00".
  final String quando;
  final String nota;
}

class Proibido {
  const Proibido({required this.nome, this.motivo = '', this.nota = ''});

  final String nome;
  final String motivo;
  final String nota;
}

class Toma {
  Toma({required this.medicamento, required this.momento, this.tomadaEm});

  final Medicamento medicamento;
  final DateTime momento;
  DateTime? tomadaEm;
}

class Caderneta {
  Caderneta({
    required this.nome,
    required this.especie,
    required this.cor,
    this.animal = false,
    List<Medicamento>? emUso,
    List<Proibido>? naoUsar,
    List<Toma>? tomas,
  }) : emUso = emUso ?? [],
       naoUsar = naoUsar ?? [],
       tomas = tomas ?? [];

  final String nome;

  /// "Pessoa", "Gata", "Cão"...
  final String especie;
  final CorCapa cor;
  final bool animal;
  final List<Medicamento> emUso;
  final List<Proibido> naoUsar;
  final List<Toma> tomas;

  /// Procura [medicamento] na lista "Não usar", sem ligar a acentos nem a
  /// maiúsculas. "Paracetamol 500 mg" encontra "paracetamol".
  ///
  /// Compara só nomes. Não reconhece marcas ("Ben-u-ron") nem famílias
  /// (amoxicilina é uma penicilina). Isso exige uma base de dados oficial.
  Proibido? proibido(String medicamento) {
    final procura = normalizar(medicamento);
    for (final p in naoUsar) {
      final nome = normalizar(p.nome);
      if (nome.isNotEmpty && procura.contains(nome)) return p;
    }
    return null;
  }

  Duration? atraso(Toma toma, DateTime agora) {
    if (toma.tomadaEm != null) return null;
    final d = agora.difference(toma.momento);
    return d > toleranciaAtraso ? d : null;
  }

  /// A toma por fazer mais antiga, ignorando as que estão proibidas.
  Toma? get seguinte {
    Toma? r;
    for (final t in tomas) {
      if (t.tomadaEm != null || proibido(t.medicamento.nome) != null) continue;
      if (r == null || t.momento.isBefore(r.momento)) r = t;
    }
    return r;
  }
}

/// Guarda as cadernetas em memória. Perdem-se ao fechar a app.
class Cadernetas extends ChangeNotifier {
  Cadernetas(this.lista, {this.relogio = DateTime.now});

  final List<Caderneta> lista;
  final Relogio relogio;

  void alternarToma(Toma toma) {
    toma.tomadaEm = toma.tomadaEm == null ? relogio() : null;
    notifyListeners();
  }

  /// Junta um medicamento, com uma toma por hora. As horas que já passaram
  /// só contam a partir de amanhã. Lança [StateError] se estiver proibido.
  void juntarMedicamento(
    Caderneta caderneta, {
    required String nome,
    required String dose,
    required List<(int, int)> horas,
  }) {
    if (caderneta.proibido(nome) != null) {
      throw StateError('Medicamento na lista "Não usar"');
    }
    final agora = relogio();
    final ordenadas = [...horas]
      ..sort((a, b) => (a.$1 * 60 + a.$2).compareTo(b.$1 * 60 + b.$2));
    final m = Medicamento(
      nome: nome,
      dose: dose,
      quando: juntarComE([
        for (final (h, min) in ordenadas) horaTexto(DateTime(0, 1, 1, h, min)),
      ]),
      nota: 'Desde ${agora.day} de ${meses[agora.month - 1]}',
    );
    caderneta.emUso.add(m);
    for (final (h, min) in ordenadas) {
      final momento = DateTime(agora.year, agora.month, agora.day, h, min);
      if (momento.isBefore(agora)) continue;
      caderneta.tomas.add(Toma(medicamento: m, momento: momento));
    }
    caderneta.tomas.sort((a, b) => a.momento.compareTo(b.momento));
    notifyListeners();
  }

  void juntarProibido(Caderneta caderneta, Proibido p) {
    caderneta.naoUsar.add(p);
    notifyListeners();
  }
}

const meses = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];
const _dias = [
  'Segunda',
  'Terça',
  'Quarta',
  'Quinta',
  'Sexta',
  'Sábado',
  'Domingo',
];

String _dois(int n) => n.toString().padLeft(2, '0');

String horaTexto(DateTime d) => '${_dois(d.hour)}:${_dois(d.minute)}';

String dataTexto(DateTime d) =>
    '${_dias[d.weekday - 1]}, ${d.day} de ${meses[d.month - 1]}';

/// "40 min", "2 h", "2 h 05 min".
String duracaoTexto(Duration d) {
  if (d.inHours == 0) return '${d.inMinutes} min';
  final resto = d.inMinutes % 60;
  return resto == 0 ? '${d.inHours} h' : '${d.inHours} h ${_dois(resto)} min';
}

String juntarComE(List<String> partes) => partes.length < 2
    ? partes.join()
    : '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';

/// Lê "8:00, 20:00". Devolve null se alguma hora não existir.
List<(int, int)>? lerHoras(String texto) {
  final horas = <(int, int)>{};
  for (final parte in texto.split(RegExp(r'[,;]|\be\b'))) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(parte.trim());
    if (m == null) return null;
    final h = int.parse(m[1]!), min = int.parse(m[2]!);
    if (h > 23 || min > 59) return null;
    horas.add((h, min));
  }
  return horas.toList();
}

String normalizar(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const para = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final l in s.toLowerCase().trim().split('')) {
    final i = de.indexOf(l);
    b.write(i < 0 ? l : para[i]);
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ');
}

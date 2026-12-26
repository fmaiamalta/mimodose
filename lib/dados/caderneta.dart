import 'package:flutter/foundation.dart';

import '../design/cores.dart';

typedef Relogio = DateTime Function();

/// Só avisa de atraso passados estes minutos.
const toleranciaAtraso = Duration(minutes: 15);

/// A folha de um dia vai das 04:00 às 04:00. Assim, a toma da meia-noite
/// fica na folha do dia que acaba e não desaparece às 00:01.
const horaViragem = 4;

/// O dia da folha aberta em [agora], à meia-noite.
DateTime diaDaFolha(DateTime agora) => DateTime(
  agora.year,
  agora.month,
  agora.hour < horaViragem ? agora.day - 1 : agora.day,
);

class Medicamento {
  Medicamento({
    required this.id,
    required this.nome,
    required this.dose,
    this.horas = const [],
    this.frequencia = '',
    this.nota = '',
    this.desde,
    this.retiradoEm,
  });

  factory Medicamento.deJson(Map<String, dynamic> j) => Medicamento(
    id: j['id'] as int,
    nome: j['nome'] as String,
    dose: j['dose'] as String,
    horas: [
      for (final h in j['horas'] as List)
        lerHoras(h as String)?.single ??
            (throw FormatException('Hora inválida', h)),
    ],
    frequencia: j['frequencia'] as String,
    nota: j['nota'] as String,
    desde: _data(j['desde']),
    retiradoEm: _data(j['retiradoEm']),
  );

  final int id;
  final String nome;
  final String dose;

  /// Horas das tomas de todos os dias. Vazio se não for diário.
  final List<(int, int)> horas;

  /// Só para o que não é diário, por exemplo "De 3 em 3 meses".
  final String frequencia;
  final String nota;

  /// Não há tomas antes deste momento.
  final DateTime? desde;

  /// Fica guardado depois de retirado, para não perder as tomas já feitas.
  DateTime? retiradoEm;

  /// Texto para a lista, por exemplo "08:00 e 20:00".
  String get quando => horas.isEmpty
      ? frequencia
      : juntarComE([for (final (h, m) in horas) '${_dois(h)}:${_dois(m)}']);

  Map<String, dynamic> paraJson() => {
    'id': id,
    'nome': nome,
    'dose': dose,
    'horas': [for (final (h, m) in horas) '${_dois(h)}:${_dois(m)}'],
    'frequencia': frequencia,
    'nota': nota,
    'desde': desde?.toIso8601String(),
    'retiradoEm': retiradoEm?.toIso8601String(),
  };
}

class Proibido {
  const Proibido({required this.nome, this.motivo = '', this.nota = ''});

  factory Proibido.deJson(Map<String, dynamic> j) => Proibido(
    nome: j['nome'] as String,
    motivo: j['motivo'] as String,
    nota: j['nota'] as String,
  );

  final String nome;
  final String motivo;
  final String nota;

  Map<String, dynamic> paraJson() => {
    'nome': nome,
    'motivo': motivo,
    'nota': nota,
  };
}

/// Uma toma na folha de um dia. Calculada a partir do horário, não guardada.
class Toma {
  const Toma({required this.medicamento, required this.momento, this.tomadaEm});

  final Medicamento medicamento;
  final DateTime momento;
  final DateTime? tomadaEm;

  String get _chave => '${medicamento.id}@${momento.toIso8601String()}';
}

class Caderneta {
  Caderneta({
    required this.nome,
    required this.especie,
    required this.cor,
    this.animal = false,
    List<Medicamento>? medicamentos,
    List<Proibido>? naoUsar,
    Map<String, DateTime>? registos,
  }) : medicamentos = medicamentos ?? [],
       naoUsar = naoUsar ?? [],
       _registos = registos ?? {};

  factory Caderneta.deJson(Map<String, dynamic> j) => Caderneta(
    nome: j['nome'] as String,
    especie: j['especie'] as String,
    cor: CorCapa.values.byName(j['cor'] as String),
    animal: j['animal'] as bool,
    medicamentos: [
      for (final m in j['medicamentos'] as List)
        Medicamento.deJson(m as Map<String, dynamic>),
    ],
    naoUsar: [
      for (final p in j['naoUsar'] as List)
        Proibido.deJson(p as Map<String, dynamic>),
    ],
    registos: {
      for (final MapEntry(:key, :value)
          in (j['registos'] as Map<String, dynamic>).entries)
        key: DateTime.parse(value as String),
    },
  );

  final String nome;

  /// "Pessoa", "Gata", "Cão"...
  final String especie;
  final CorCapa cor;
  final bool animal;

  /// Todos, incluindo os retirados. Para mostrar, usa [emUso].
  final List<Medicamento> medicamentos;
  final List<Proibido> naoUsar;

  /// Hora real de cada toma feita, por medicamento e hora marcada.
  final Map<String, DateTime> _registos;

  Iterable<Medicamento> get emUso =>
      medicamentos.where((m) => m.retiradoEm == null);

  Map<String, dynamic> paraJson() => {
    'nome': nome,
    'especie': especie,
    'cor': cor.name,
    'animal': animal,
    'medicamentos': [for (final m in medicamentos) m.paraJson()],
    'naoUsar': [for (final p in naoUsar) p.paraJson()],
    'registos': {
      for (final MapEntry(:key, :value) in _registos.entries)
        key: value.toIso8601String(),
    },
  };

  /// As tomas da folha aberta em [agora], por ordem.
  List<Toma> tomas(DateTime agora) {
    final dia = diaDaFolha(agora);
    final lista = <Toma>[];
    for (final m in medicamentos) {
      for (final (h, min) in m.horas) {
        final momento = DateTime(
          dia.year,
          dia.month,
          h < horaViragem ? dia.day + 1 : dia.day,
          h,
          min,
        );
        final porFazer = Toma(medicamento: m, momento: momento);
        final feita = _registos[porFazer._chave];
        final antes = m.desde != null && momento.isBefore(m.desde!);
        if (feita == null && (antes || m.retiradoEm != null)) continue;
        lista.add(Toma(medicamento: m, momento: momento, tomadaEm: feita));
      }
    }
    return lista..sort((a, b) => a.momento.compareTo(b.momento));
  }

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

  /// A primeira toma por fazer da folha, ignorando as que estão proibidas.
  Toma? seguinte(DateTime agora) => tomas(agora)
      .where((t) => t.tomadaEm == null && proibido(t.medicamento.nome) == null)
      .firstOrNull;
}

/// Todas as cadernetas. Cada alteração é guardada logo a seguir.
class Cadernetas extends ChangeNotifier {
  Cadernetas(this.lista, {this.relogio = DateTime.now, this.guardar});

  final List<Caderneta> lista;
  final Relogio relogio;

  /// Escreve o estado atual. Null para não guardar nada.
  final Future<void> Function(List<Caderneta> lista)? guardar;

  /// true se a última escrita falhou. Os ecrãs avisam.
  bool falhouGuardar = false;
  Future<void> _fila = Future.value();

  /// Termina quando não houver nada por escrever.
  Future<void> get guardado => _fila;

  void _mudou() {
    notifyListeners();
    tentarGuardar();
  }

  /// Uma escrita de cada vez, para a mais antiga nunca ficar por cima.
  void tentarGuardar() {
    final escrever = guardar;
    if (escrever == null) return;
    _fila = _fila.then((_) async {
      var falhou = false;
      try {
        await escrever(lista);
      } catch (e) {
        debugPrint('Falha ao guardar: $e');
        falhou = true;
      }
      if (falhou != falhouGuardar) {
        falhouGuardar = falhou;
        notifyListeners();
      }
    });
  }

  void juntarCaderneta(Caderneta c) {
    lista.add(c);
    _mudou();
  }

  void juntarVarias(Iterable<Caderneta> novas) {
    lista.addAll(novas);
    _mudou();
  }

  void apagarCaderneta(Caderneta c) {
    lista.remove(c);
    _mudou();
  }

  void alternarToma(Caderneta caderneta, Toma toma) {
    if (caderneta._registos.remove(toma._chave) == null) {
      caderneta._registos[toma._chave] = relogio();
    }
    _mudou();
  }

  /// Junta um medicamento diário. As horas de hoje que já passaram só contam
  /// a partir de amanhã. Lança [StateError] se estiver proibido.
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
    int ordem((int, int) h) =>
        (h.$1 < horaViragem ? h.$1 + 24 : h.$1) * 60 + h.$2;
    caderneta.medicamentos.add(
      Medicamento(
        id: caderneta.medicamentos.fold(0, (n, m) => m.id > n ? m.id : n) + 1,
        nome: nome,
        dose: dose,
        horas: [...horas]..sort((a, b) => ordem(a).compareTo(ordem(b))),
        nota: 'Desde ${agora.day} de ${meses[agora.month - 1]}',
        desde: agora,
      ),
    );
    _mudou();
  }

  /// Deixa de aparecer a partir de agora. As tomas já feitas ficam.
  void retirarMedicamento(Medicamento m) {
    m.retiradoEm = relogio();
    _mudou();
  }

  void juntarProibido(Caderneta caderneta, Proibido p) {
    caderneta.naoUsar.add(p);
    _mudou();
  }

  void retirarProibido(Caderneta caderneta, Proibido p) {
    caderneta.naoUsar.remove(p);
    _mudou();
  }
}

DateTime? _data(Object? j) => j == null ? null : DateTime.parse(j as String);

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

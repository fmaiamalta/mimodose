import 'caderneta.dart';

/// O iPhone só guarda 64 avisos marcados por app. Fica uma folga.
const maximoAvisos = 60;
const diasDeAvisos = 14;

class Aviso {
  const Aviso({
    required this.id,
    required this.momento,
    required this.titulo,
    required this.texto,
    this.caderneta,
  });

  final int id;
  final DateTime momento;
  final String titulo;
  final String texto;

  /// Nome da caderneta a abrir quando se toca no aviso.
  final String? caderneta;
}

class PlanoAvisos {
  const PlanoAvisos({required this.marcar, required this.limpar});

  final List<Aviso> marcar;

  /// Avisos que podem estar à vista e já não fazem sentido.
  final List<int> limpar;
}

/// O mesmo número para a mesma caderneta e a mesma hora, sempre abaixo de
/// 2^31. Assim um aviso novo nunca substitui outro ainda à vista.
int _id(DateTime momento, int caderneta) =>
    (momento.millisecondsSinceEpoch ~/ 60000 % (1 << 22)) * 512 +
    caderneta % 512;

/// Calcula os avisos a partir de [agora], um por caderneta e hora.
///
/// São avisos com data, não repetições diárias: uma repetição tocava mesmo
/// com a toma já carimbada, e isso convida a tomar duas vezes.
PlanoAvisos planearAvisos(
  List<Caderneta> cadernetas,
  DateTime agora, {
  int maximo = maximoAvisos,
}) {
  final hoje = diaDaFolha(agora);
  final avisos = <Aviso>[];
  final limpar = <int>[];
  for (final (indice, c) in cadernetas.indexed) {
    for (var d = 0; d < diasDeAvisos; d++) {
      final meioDia = DateTime(hoje.year, hoje.month, hoje.day + d, 12);
      final porHora = <DateTime, List<Toma>>{};
      for (final t in c.tomas(meioDia)) {
        porHora.putIfAbsent(t.momento, () => []).add(t);
      }
      porHora.forEach((momento, tomas) {
        final porFazer = [
          for (final t in tomas)
            if (t.tomadaEm == null && c.proibido(t.medicamento.nome) == null) t,
        ];
        final id = _id(momento, indice);
        if (porFazer.isEmpty) {
          limpar.add(id);
        } else if (momento.isAfter(agora)) {
          avisos.add(
            Aviso(
              id: id,
              momento: momento,
              titulo: '${c.nome}, ${horaTexto(momento)}',
              texto: [
                for (final t in porFazer)
                  '${t.medicamento.nome}: ${t.medicamento.dose}',
              ].join('\n'),
              caderneta: c.nome,
            ),
          );
        }
      });
    }
  }
  if (avisos.isEmpty) return PlanoAvisos(marcar: const [], limpar: limpar);

  avisos.sort((a, b) => a.momento.compareTo(b.momento));
  final marcar = avisos.take(maximo - 1).toList();
  marcar.add(
    Aviso(
      id: 0,
      momento: marcar.last.momento.add(const Duration(minutes: 5)),
      titulo: 'Abre a mimodose',
      texto: 'Os avisos param aqui. Abre a app para marcar os próximos dias.',
    ),
  );
  return PlanoAvisos(marcar: marcar, limpar: limpar);
}

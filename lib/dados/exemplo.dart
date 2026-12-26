import '../design/cores.dart';
import 'caderneta.dart';

/// Dados inventados para ver a app a funcionar. Não são indicação médica.
Cadernetas cadernetasDeExemplo({Relogio relogio = DateTime.now}) {
  final hoje = relogio();
  DateTime as(int h, [int min = 0, int dias = 0]) =>
      DateTime(hoje.year, hoje.month, hoje.day + dias, h, min);

  const tensao = Medicamento(
    nome: 'Comprimido da tensão',
    dose: '1 comprimido, com água',
    quando: '09:00',
  );
  const vitamina = Medicamento(
    nome: 'Vitamina D',
    dose: '1 comprimido, ao jantar',
    quando: '20:00',
  );
  const amoxicilina = Medicamento(
    nome: 'Amoxicilina 500 mg',
    dose: '1 cápsula, depois de comer',
    quando: '08:00, 16:00 e 00:00',
  );
  const gotas = Medicamento(
    nome: 'Gotas para os olhos',
    dose: '1 gota em cada olho',
    quando: '08:00 e 20:00',
    nota: 'Indicado pela veterinária',
  );
  const desparasitante = Medicamento(
    nome: 'Desparasitante',
    dose: '1 comprimido',
    quando: 'De 3 em 3 meses',
    nota: 'Próxima toma a 15 de janeiro',
  );

  return Cadernetas([
    Caderneta(
      nome: 'Avó Rosa',
      especie: 'Pessoa',
      cor: CorCapa.areia,
      emUso: [tensao, vitamina],
      naoUsar: [const Proibido(nome: 'Penicilina', motivo: 'Alergia')],
      tomas: [
        Toma(medicamento: tensao, momento: as(9)),
        Toma(medicamento: vitamina, momento: as(20)),
      ],
    ),
    Caderneta(
      nome: 'João',
      especie: 'Pessoa',
      cor: CorCapa.azul,
      emUso: [amoxicilina],
      naoUsar: [const Proibido(nome: 'Ibuprofeno', motivo: 'Alergia')],
      tomas: [
        Toma(medicamento: amoxicilina, momento: as(8), tomadaEm: as(8, 4)),
        Toma(medicamento: amoxicilina, momento: as(16)),
        Toma(medicamento: amoxicilina, momento: as(0, 0, 1)),
      ],
    ),
    Caderneta(
      nome: 'Mimi',
      especie: 'Gata',
      cor: CorCapa.laranja,
      animal: true,
      emUso: [gotas, desparasitante],
      naoUsar: [
        const Proibido(
          nome: 'Paracetamol',
          motivo: 'Tóxico para gatos',
          nota: 'Indicado pela veterinária',
        ),
        const Proibido(
          nome: 'Ibuprofeno',
          motivo: 'Tóxico para gatos',
          nota: 'Indicado pela veterinária',
        ),
        const Proibido(
          nome: 'Permetrina',
          motivo: 'Tóxica para gatos',
          nota: 'Existe em antiparasitários para cães',
        ),
      ],
      tomas: [
        Toma(medicamento: gotas, momento: as(8), tomadaEm: as(8, 10)),
        Toma(medicamento: gotas, momento: as(20)),
      ],
    ),
  ], relogio: relogio);
}

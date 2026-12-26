import '../design/cores.dart';
import 'caderneta.dart';

/// Dados inventados para ver a app a funcionar. Não são indicação médica.
List<Caderneta> cadernetasDeExemplo(DateTime agora) {
  final dia = diaDaFolha(agora);
  DateTime as(int h, int min) => DateTime(dia.year, dia.month, dia.day, h, min);
  // Só carimba o que já passou.
  Map<String, DateTime> feita(DateTime marcada, DateTime real) =>
      real.isAfter(agora) ? {} : {'1@${marcada.toIso8601String()}': real};
  const veterinaria = 'Indicado pela veterinária';

  return [
    Caderneta(
      nome: 'Avó Rosa',
      especie: 'Pessoa',
      cor: CorCapa.areia,
      medicamentos: [
        Medicamento(
          id: 1,
          nome: 'Comprimido da tensão',
          dose: '1 comprimido, com água',
          horas: const [(9, 0)],
        ),
        Medicamento(
          id: 2,
          nome: 'Vitamina D',
          dose: '1 comprimido, ao jantar',
          horas: const [(20, 0)],
        ),
      ],
      naoUsar: [const Proibido(nome: 'Penicilina', motivo: 'Alergia')],
    ),
    Caderneta(
      nome: 'João',
      especie: 'Pessoa',
      cor: CorCapa.azul,
      medicamentos: [
        Medicamento(
          id: 1,
          nome: 'Amoxicilina 500 mg',
          dose: '1 cápsula, depois de comer',
          horas: const [(8, 0), (16, 0), (0, 0)],
        ),
      ],
      naoUsar: [const Proibido(nome: 'Ibuprofeno', motivo: 'Alergia')],
      registos: feita(as(8, 0), as(8, 4)),
    ),
    Caderneta(
      nome: 'Mimi',
      especie: 'Gata',
      cor: CorCapa.laranja,
      animal: true,
      medicamentos: [
        Medicamento(
          id: 1,
          nome: 'Gotas para os olhos',
          dose: '1 gota em cada olho',
          horas: const [(8, 0), (20, 0)],
          nota: veterinaria,
        ),
        Medicamento(
          id: 2,
          nome: 'Desparasitante',
          dose: '1 comprimido',
          frequencia: 'De 3 em 3 meses',
          nota: veterinaria,
        ),
      ],
      naoUsar: [
        const Proibido(
          nome: 'Paracetamol',
          motivo: 'Tóxico para gatos',
          nota: veterinaria,
        ),
        const Proibido(
          nome: 'Ibuprofeno',
          motivo: 'Tóxico para gatos',
          nota: veterinaria,
        ),
        const Proibido(
          nome: 'Permetrina',
          motivo: 'Tóxica para gatos',
          nota: 'Existe em antiparasitários para cães',
        ),
      ],
      registos: feita(as(8, 0), as(8, 10)),
    ),
  ];
}

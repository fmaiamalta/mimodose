# mimodose

App para registar a medicação de pessoas e animais. Cada um tem a sua caderneta, com o que toma e o que não pode usar.

## Correr

Precisas do Flutter 3.44 ou mais recente.

```bash
flutter pub get
```

```bash
flutter run
```

```bash
flutter test
```

## Onde está cada coisa

| Pasta | Conteúdo |
| --- | --- |
| `lib/design` | Cores (claro e escuro), textos, medidas e tema |
| `lib/componentes` | Carimbo, linha de toma, capa, campo, separadores, bloqueio e avisos |
| `lib/dados` | Cadernetas, regras de atraso e de bloqueio, dados de exemplo |
| `lib/ecras` | Cadernetas, folha do dia, medicamentos e formulários |

## Regras do design

- Lê as cores com `context.cores`. Não escrevas valores hexadecimais nos ecrãs.
- O vermelho serve só para "não usar" e erros. Nunca é cor de capa.
- O azul do carimbo serve só para "tomada".
- Passa nomes e doses por `doseUnida()`, para "500 mg" nunca se partir em duas linhas.
- Nenhum texto fica abaixo de 16.

## Dados

- `Armazem` guarda tudo num JSON com número de versão. Se mudares o formato, sobe a versão e trata a antiga.
- As tomas não são guardadas: calculam-se a partir do horário. Só fica registada a hora real de cada carimbo.
- A folha de um dia vai das 04:00 às 04:00, para a toma da meia-noite não desaparecer.

## Avisos

- `planearAvisos` calcula os avisos e `GestorAvisos` marca-os de novo a cada alteração e sempre que a app volta ao ecrã.
- São avisos com data, não repetições diárias. Uma repetição tocava mesmo com a toma já carimbada.
- O iPhone guarda no máximo 64 avisos por app. Marcamos até 14 dias, com um máximo de 60, e o último pede para abrir a app.
- No Android, a hora exata precisa da autorização "Alarmes e lembretes". Sem ela, os avisos chegam mais ou menos à hora.

## Limites atuais

- Os dados ficam só no telemóvel, sem cifra própria e sem cópia feita pela app. Desinstalar apaga-os.
- Os medicamentos juntados na app são diários. Ainda não há dias alternados nem data de fim.
- O bloqueio compara nomes. Não reconhece marcas (Ben-u-ron é paracetamol) nem famílias (amoxicilina é uma penicilina). Não confies nele como verificação médica.
- Não há ecrã de histórico. As tomas feitas já ficam guardadas.

As fontes Archivo e Archivo Narrow têm licença SIL OFL, incluída em `assets/fontes`.

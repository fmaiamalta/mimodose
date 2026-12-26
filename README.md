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

## Limites atuais

- Os dados são de exemplo e ficam em memória: perdem-se ao fechar a app.
- O bloqueio compara nomes. Não reconhece marcas (Ben-u-ron é paracetamol) nem famílias (amoxicilina é uma penicilina). Não confies nele como verificação médica.
- Não há notificações, criação de cadernetas nem histórico.

As fontes Archivo e Archivo Narrow têm licença SIL OFL, incluída em `assets/fontes`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mimodose/componentes/avisos.dart';
import 'package:mimodose/componentes/carimbo.dart';
import 'package:mimodose/dados/exemplo.dart';
import 'package:mimodose/main.dart';

Future<void> abrir(
  WidgetTester t, {
  double escala = 1,
  bool escuro = false,
}) async {
  t.view.physicalSize = const Size(360, 780);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = escala;
  t.platformDispatcher.platformBrightnessTestValue = escuro
      ? Brightness.dark
      : Brightness.light;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.pumpWidget(
    MimodoseApp(
      cadernetas: cadernetasDeExemplo(
        relogio: () => DateTime(2026, 12, 26, 9, 40),
      ),
    ),
  );
}

Future<void> tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> abrirMedicamentos(WidgetTester t) async {
  await t.scrollUntilVisible(
    find.text('Ver medicamentos'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tocar(t, find.text('Ver medicamentos'));
}

Future<void> abrirMedicamentosDaMimi(WidgetTester t) async {
  await t.scrollUntilVisible(find.text('Mimi'), 200);
  await tocar(t, find.text('Mimi'));
  await abrirMedicamentos(t);
}

void main() {
  setUpAll(() async {
    for (final (familia, pesos) in [
      ('Archivo', ['Archivo-400', 'Archivo-700', 'Archivo-800']),
      ('ArchivoNarrow', ['ArchivoNarrow-700']),
    ]) {
      final f = FontLoader(familia);
      for (final p in pesos) {
        f.addFont(rootBundle.load('assets/fontes/$p.ttf'));
      }
      await f.load();
    }
  });

  testWidgets('carimba com a hora real e anula', (t) async {
    await abrir(t);
    expect(find.text('Atrasada 40 min'), findsOneWidget);
    await tocar(t, find.text('Avó Rosa'));
    expect(find.byType(Carimbo), findsNothing);

    await tocar(t, find.text('Carimbar').first);
    expect(find.text('09:40'), findsOneWidget);
    expect(find.text('Atrasada 40 min'), findsNothing);

    await tocar(t, find.byType(Carimbo));
    expect(find.byType(Carimbo), findsNothing);
    expect(find.text('Atrasada 40 min'), findsOneWidget);
  });

  testWidgets('cada folha só mostra os medicamentos do seu dono', (t) async {
    await abrir(t);
    await tocar(t, find.text('Avó Rosa'));
    expect(find.text('Vitamina D'), findsOneWidget);
    await tocar(t, find.text('João'));
    expect(find.text('Vitamina D'), findsNothing);
    expect(find.text('Não usar: ibuprofeno'), findsOneWidget);
  });

  testWidgets('paracetamol fica bloqueado para a Mimi', (t) async {
    await abrir(t);
    await abrirMedicamentosDaMimi(t);
    await tocar(t, find.text('Juntar medicamento'));
    await t.enterText(find.byType(TextField).first, 'Paracetamol 500 mg');
    await tocar(t, find.text('Juntar medicamento').last);
    expect(find.byType(Bloqueio), findsOneWidget);
    expect(find.text('Mimi não pode tomar paracetamol'), findsOneWidget);

    await tocar(t, find.text('Escolher outro'));
    expect(find.byType(Bloqueio), findsNothing);
    await tocar(t, find.text('Juntar medicamento').last);
    expect(find.text('Escreve o nome do medicamento.'), findsOneWidget);
  });

  testWidgets('junta um medicamento permitido à folha', (t) async {
    await abrir(t);
    await abrirMedicamentosDaMimi(t);
    await tocar(t, find.text('Juntar medicamento'));
    final campos = find.byType(TextField);
    await t.enterText(campos.at(0), 'Xarope');
    await t.enterText(campos.at(1), '5 ml');
    await t.enterText(campos.at(2), '25:00');
    await tocar(t, find.text('Juntar medicamento').last);
    expect(find.text('Escreve uma hora entre 00:00 e 23:59.'), findsOneWidget);
    await t.enterText(campos.at(2), '12:00');
    await tocar(t, find.text('Juntar medicamento').last);
    await tocar(t, find.byTooltip('Voltar'));
    expect(find.text('Xarope'), findsOneWidget);
    expect(find.text('5\u00A0ml'), findsOneWidget);
  });

  testWidgets('proibir um medicamento em uso tira-lhe o quadrado', (t) async {
    await abrir(t);
    await tocar(t, find.text('Avó Rosa'));
    await tocar(t, find.text('Não usar: penicilina'));
    await tocar(t, find.text('Juntar à lista'));
    await t.enterText(find.byType(TextField).first, 'Vitamina D');
    await tocar(t, find.text('Juntar à lista').last);
    await tocar(t, find.byTooltip('Voltar'));
    expect(find.text('Carimbar'), findsOneWidget);
    expect(find.text('USAR'), findsOneWidget);
  });

  testWidgets('o leitor de ecrã diz o que cada quadrado carimba', (t) async {
    final s = t.ensureSemantics();
    await abrir(t);
    await tocar(t, find.text('Avó Rosa'));
    expect(
      find.bySemanticsLabel('Carimbar Comprimido da tensão, das 09:00'),
      findsOneWidget,
    );
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    s.dispose();
  });

  for (final escuro in [false, true]) {
    testWidgets('texto a 200% cabe, escuro: $escuro', (t) async {
      await abrir(t, escala: 2, escuro: escuro);
      await tocar(t, find.text('Avó Rosa'));
      await abrirMedicamentos(t);
      await tocar(t, find.text('Não usar'));
      await tocar(t, find.text('Juntar à lista'));
      await t.enterText(find.byType(TextField).first, 'Aspirina');
      await tocar(t, find.text('Juntar à lista').last);
      expect(t.takeException(), isNull);
    });
  }
}

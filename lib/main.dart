import 'package:flutter/material.dart';

import 'dados/armazem.dart';
import 'dados/caderneta.dart';
import 'design/medidas.dart';
import 'design/tema.dart';
import 'design/textos.dart';
import 'ecras/ecra_cadernetas.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MimodoseApp(armazem: Armazem()));
}

class MimodoseApp extends StatefulWidget {
  const MimodoseApp({
    super.key,
    required this.armazem,
    this.relogio = DateTime.now,
  });

  final Armazem armazem;
  final Relogio relogio;

  @override
  State<MimodoseApp> createState() => _MimodoseAppState();
}

class _MimodoseAppState extends State<MimodoseApp> {
  Cadernetas? _cadernetas;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    _ler();
  }

  Future<void> _ler() async {
    try {
      final lista = await widget.armazem.ler();
      if (!mounted) return;
      setState(() {
        _falhou = false;
        _cadernetas = Cadernetas(
          lista,
          relogio: widget.relogio,
          guardar: widget.armazem.escrever,
        );
      });
    } catch (e) {
      debugPrint('Falha ao ler: $e');
      if (mounted) setState(() => _falhou = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cadernetas = _cadernetas;
    return MaterialApp(
      title: 'mimodose',
      debugShowCheckedModeBanner: false,
      theme: Tema.claro,
      darkTheme: Tema.escuro,
      home: cadernetas != null
          ? EcraCadernetas(cadernetas: cadernetas)
          : _falhou
          ? _ErroAoLer(aoTentar: _ler)
          : const Scaffold(),
    );
  }
}

/// Não deixa continuar: gravar por cima apagava os dados.
class _ErroAoLer extends StatelessWidget {
  const _ErroAoLer({required this.aoTentar});

  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Espaco.e20),
        children: [
          const Text('Não consegui abrir as cadernetas', style: Textos.titulo),
          const SizedBox(height: Espaco.e12),
          const Text(
            'Os dados continuam guardados no telemóvel. Não desinstales a '
            'app, porque isso apaga-os.',
            style: Textos.texto,
          ),
          const SizedBox(height: Espaco.e20),
          FilledButton(
            onPressed: aoTentar,
            child: const Text('Tentar outra vez'),
          ),
        ],
      ),
    ),
  );
}

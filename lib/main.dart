import 'package:flutter/material.dart';

import 'dados/armazem.dart';
import 'dados/avisos.dart';
import 'dados/caderneta.dart';
import 'design/medidas.dart';
import 'design/tema.dart';
import 'design/textos.dart';
import 'ecras/ecra_cadernetas.dart';
import 'ecras/ecra_folha.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MimodoseApp(armazem: Armazem(), avisos: AvisosTelemovel()));
}

class MimodoseApp extends StatefulWidget {
  const MimodoseApp({
    super.key,
    required this.armazem,
    required this.avisos,
    this.relogio = DateTime.now,
  });

  final Armazem armazem;
  final Avisos avisos;
  final Relogio relogio;

  @override
  State<MimodoseApp> createState() => _MimodoseAppState();
}

class _MimodoseAppState extends State<MimodoseApp> {
  Cadernetas? _cadernetas;
  GestorAvisos? _gestor;
  bool _falhou = false;
  final _navegador = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Ao voltar à app, a autorização ou o fuso podem ter mudado.
    _ciclo = AppLifecycleListener(onResume: () => _gestor?.atualizar());
    _ler();
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _gestor?.dispose();
    super.dispose();
  }

  Future<void> _ligarAvisos(GestorAvisos gestor) async {
    String? nome;
    try {
      nome = await widget.avisos.iniciar(_abrir);
    } catch (e) {
      debugPrint('Falha ao iniciar os avisos: $e');
    }
    if (!mounted) return;
    if (nome != null) _abrir(nome);
    await gestor.atualizar();
  }

  /// Abre a folha de quem tem a toma do aviso.
  void _abrir(String nome) {
    final cadernetas = _cadernetas;
    final navegador = _navegador.currentState;
    if (cadernetas == null || navegador == null) return;
    final i = cadernetas.lista.indexWhere((c) => c.nome == nome);
    if (i < 0) return;
    navegador.popUntil((r) => r.isFirst);
    navegador.push(
      MaterialPageRoute<void>(
        builder: (_) => EcraFolha(cadernetas: cadernetas, inicial: i),
      ),
    );
  }

  Future<void> _ler() async {
    try {
      final lista = await widget.armazem.ler();
      if (!mounted) return;
      final cadernetas = Cadernetas(
        lista,
        relogio: widget.relogio,
        guardar: widget.armazem.escrever,
      );
      final gestor = GestorAvisos(cadernetas, widget.avisos);
      setState(() {
        _falhou = false;
        _cadernetas = cadernetas;
        _gestor = gestor;
      });
      _ligarAvisos(gestor);
    } catch (e) {
      debugPrint('Falha ao ler: $e');
      if (mounted) setState(() => _falhou = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cadernetas = _cadernetas;
    final gestor = _gestor;
    return MaterialApp(
      navigatorKey: _navegador,
      title: 'mimodose',
      debugShowCheckedModeBanner: false,
      theme: Tema.claro,
      darkTheme: Tema.escuro,
      home: cadernetas != null && gestor != null
          ? EcraCadernetas(cadernetas: cadernetas, gestor: gestor)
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

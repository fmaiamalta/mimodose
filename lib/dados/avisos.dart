import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'caderneta.dart';
import 'plano_avisos.dart';

enum EstadoAvisos {
  aVerificar,
  ligados,

  /// O Android não deixa marcar a hora exata: podem chegar tarde.
  aproximados,
  desligados,

  /// O sistema recusou marcar os avisos.
  falhou,
}

/// O que a app precisa do sistema de notificações.
abstract class Avisos {
  /// Prepara o sistema. Devolve a caderneta do aviso que abriu a app.
  Future<String?> iniciar(void Function(String caderneta) aoTocar);
  Future<EstadoAvisos> estado();

  /// Pede a autorização que faltar em [atual].
  Future<void> pedir(EstadoAvisos atual);

  /// Troca todos os avisos marcados pelos do [plano].
  Future<void> marcar(PlanoAvisos plano);
}

/// Mantém os avisos iguais às cadernetas.
class GestorAvisos extends ChangeNotifier {
  GestorAvisos(this.cadernetas, this.avisos) {
    cadernetas.addListener(atualizar);
  }

  final Cadernetas cadernetas;
  final Avisos avisos;
  EstadoAvisos estado = EstadoAvisos.aVerificar;
  Future<void>? _emCurso;
  bool _repetir = false;
  bool _fechado = false;

  /// Marca tudo de novo. Se já estiver a marcar, repete no fim com os dados
  /// mais recentes.
  Future<void> atualizar() {
    _repetir = true;
    return _emCurso ??= _correr().whenComplete(() => _emCurso = null);
  }

  Future<void> _correr() async {
    while (_repetir && !_fechado) {
      _repetir = false;
      EstadoAvisos novo;
      try {
        novo = await avisos.estado();
        if (novo != EstadoAvisos.desligados) {
          await avisos.marcar(
            planearAvisos(cadernetas.lista, cadernetas.relogio()),
          );
        }
      } catch (e) {
        debugPrint('Falha nos avisos: $e');
        novo = EstadoAvisos.falhou;
      }
      if (_fechado) return;
      if (novo != estado) {
        estado = novo;
        notifyListeners();
      }
    }
  }

  Future<void> ligar() async {
    try {
      await avisos.pedir(estado);
    } catch (e) {
      debugPrint('Falha ao pedir autorização: $e');
    }
    await atualizar();
  }

  @override
  void dispose() {
    _fechado = true;
    cadernetas.removeListener(atualizar);
    super.dispose();
  }
}

/// Notificações do Android e do iPhone.
class AvisosTelemovel implements Avisos {
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<String?> iniciar(void Function(String caderneta) aoTocar) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_aviso'),
        // A autorização só se pede quando a pessoa toca para ligar.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final nome = r.payload;
        if (nome != null && nome.isNotEmpty) aoTocar(nome);
      },
    );
    final abertura = await _plugin.getNotificationAppLaunchDetails();
    if (abertura == null || !abertura.didNotificationLaunchApp) return null;
    return abertura.notificationResponse?.payload;
  }

  @override
  Future<EstadoAvisos> estado() async {
    final android = _android;
    if (android != null) {
      if (await android.areNotificationsEnabled() != true) {
        return EstadoAvisos.desligados;
      }
      return await android.canScheduleExactNotifications() == true
          ? EstadoAvisos.ligados
          : EstadoAvisos.aproximados;
    }
    final permissoes = await _ios?.checkPermissions();
    return permissoes?.isEnabled == true
        ? EstadoAvisos.ligados
        : EstadoAvisos.desligados;
  }

  @override
  Future<void> pedir(EstadoAvisos atual) async {
    if (atual == EstadoAvisos.falhou) return;
    if (atual == EstadoAvisos.aproximados) {
      await _android?.requestExactAlarmsPermission();
      return;
    }
    final aceite =
        await _android?.requestNotificationsPermission() ??
        await _ios?.requestPermissions(alert: true, sound: true);
    // Depois de recusar, o sistema já não pergunta: só nas definições.
    if (aceite != true) await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> marcar(PlanoAvisos plano) async {
    final exato = await _android?.canScheduleExactNotifications() ?? true;
    await _plugin.cancelAllPendingNotifications();
    for (final id in plano.limpar) {
      await _plugin.cancel(id: id);
    }
    for (final a in plano.marcar) {
      await _plugin.zonedSchedule(
        id: a.id,
        title: a.titulo,
        body: a.texto,
        payload: a.caderneta,
        // São instantes únicos, por isso UTC chega: não depende da base de
        // dados de fusos.
        scheduledDate: tz.TZDateTime.from(a.momento, tz.UTC),
        androidScheduleMode: exato
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'tomas',
            'Hora da toma',
            channelDescription: 'Avisa à hora de cada medicamento.',
            importance: Importance.max,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            // Esconde o medicamento no ecrã bloqueado, se o telemóvel
            // estiver configurado para isso.
            visibility: NotificationVisibility.private,
            styleInformation: BigTextStyleInformation(a.texto),
          ),
          iOS: const DarwinNotificationDetails(presentSound: true),
        ),
      );
    }
  }
}

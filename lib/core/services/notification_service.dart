import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:runner085/app/theme/app_colors.dart';

/// IDs fixos para cada tipo de notificação.
class NotificationIds {
  static const int dailyReminder = 1;
  static const int workoutToday = 2;
}

/// Serviço central de notificações locais.
/// Responsável por inicializar o plugin, pedir permissão e agendar lembretes.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// Silhueta branca: a barra de status do Android ignora as cores do ícone.
  static const _androidIcon = '@drawable/ic_notification';

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ── Inicialização ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    // Inicializa fusos horários (necessário para notificações agendadas) e
    // usa o fuso do aparelho. Sem isso `tz.local` fica em UTC e o lembrete
    // dispara deslocado (ex.: 17:29 virava 14:29 em Brasília).
    tz.initializeTimeZones();
    await _setLocalTimezone();

    const androidSettings =
        AndroidInitializationSettings(_androidIcon);

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
  }

  Future<void> _setLocalTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      // Fuso desconhecido pelo banco de dados: mantém UTC, mas registra.
      debugPrint('NotificationService: fuso do aparelho indisponível ($e)');
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    // Navegação ao tocar na notificação pode ser adicionada aqui
    // via GlobalKey<NavigatorState> ou GoRouter quando necessário.
  }

  // ── Permissões ────────────────────────────────────────────────────────────

  /// Solicita permissão de notificação ao usuário.
  /// Retorna true se concedida.
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return false;
  }

  /// Verifica se a permissão já foi concedida (Android 13+).
  Future<bool> hasPermission() async {
    if (kIsWeb) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.areNotificationsEnabled();
      return granted ?? false;
    }
    return true; // iOS: assume concedido se não conseguir verificar
  }

  // ── Agendamento ───────────────────────────────────────────────────────────

  /// Agenda um lembrete diário no horário especificado.
  /// Cancela qualquer lembrete anterior antes de agendar o novo.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Hora de treinar! 🏃',
    String body = 'Seu treino de hoje está esperando por você.',
  }) async {
    // Sem inicializar (web, testes) não há alarmes para gerenciar.
    if (kIsWeb || !_initialized) return;
    await cancelDailyReminder();

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Se o horário já passou hoje, agenda para amanhã.
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      'Lembrete de treino',
      channelDescription: 'Lembrete diário para não perder o treino.',
      importance: Importance.high,
      priority: Priority.high,
      icon: _androidIcon,
      color: AppColors.primaryDark,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      NotificationIds.dailyReminder,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: await _scheduleMode(),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repete diariamente
    );
  }

  /// Alarme exato quando o aparelho permite; senão, aproximado (o Android
  /// pode atrasar alguns minutos). Sem essa checagem o agendamento falha
  /// no Android 14+, que nega alarmes exatos por padrão.
  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact = await android?.canScheduleExactNotifications() ?? true;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Envia uma notificação imediata informando o treino do dia.
  Future<void> showTodayWorkoutNotification({
    required String workoutTitle,
    required int durationMinutes,
  }) async {
    // Sem inicializar (web, testes) não há alarmes para gerenciar.
    if (kIsWeb || !_initialized) return;

    const androidDetails = AndroidNotificationDetails(
      'workout_today',
      'Treino de hoje',
      channelDescription: 'Informações sobre o treino do dia.',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: _androidIcon,
      color: AppColors.primaryDark,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      NotificationIds.workoutToday,
      'Treino de hoje: $workoutTitle',
      '$durationMinutes minutos — Você consegue! 💪',
      details,
    );
  }

  // ── Cancelamento ──────────────────────────────────────────────────────────

  Future<void> cancelDailyReminder() async {
    // Sem inicializar (web, testes) não há alarmes para gerenciar.
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(NotificationIds.dailyReminder);
  }

  Future<void> cancelAll() async {
    // Sem inicializar (web, testes) não há alarmes para gerenciar.
    if (kIsWeb || !_initialized) return;
    await _plugin.cancelAll();
  }
}

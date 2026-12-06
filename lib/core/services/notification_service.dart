import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (details) {
          debugPrint('🔔 [NOTIFICATION CLICKED] Payload: ${details.payload}');
        },
      );

      // Demande d'autorisation Android 13+
      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }

      debugPrint('✅ [NOTIFICATION SERVICE] Initialisé avec succès');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION INIT FAIL] $e');
    }
  }

  // 1. Rappel Quotidien de Maintien de la Série (🔥 20h00)
  static Future<void> scheduleDailyStreakReminder({
    int streakDays = 1,
    int hour = 20,
    int minute = 0,
  }) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        1001,
        '🔥 Protégez votre Série de $streakDays jour${streakDays > 1 ? 's' : ''} !',
        'Validez une étape ce soir pour conserver votre flamme et gagner +30 XP.',
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'streak_channel',
            'Rappels de Série 🔥',
            channelDescription: 'Notifications pour éviter de perdre votre streak',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Rappel de série à $hour:$minute');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 2. Rappel Matinal de Focus (🎯 09h00)
  static Future<void> scheduleMorningFocusReminder({
    String goalTitle = '',
    int hour = 9,
    int minute = 0,
  }) async {
    try {
      final title = goalTitle.isNotEmpty ? goalTitle : 'Votre ambition du trimestre';
      await _notificationsPlugin.zonedSchedule(
        1002,
        '🎯 Focus Matinal Goalify',
        'Prenez 15 minutes aujourd\'hui pour progresser sur : « $title »',
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_channel',
            'Rappels de Focus 🎯',
            channelDescription: 'Notifications matinales pour vos objectifs',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Focus matinal à $hour:$minute');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 3. Rappel du Dimanche Soir (🗓️ 19h00)
  static Future<void> scheduleSundayResetReminder({
    int hour = 19,
    int minute = 0,
  }) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        1003,
        '🗓️ Rituel du Dimanche Soir',
        'C\'est le moment idéal pour cadrer vos objectifs SMART de la semaine avec le Maître Stratège.',
        _nextInstanceOfSundayTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'sunday_channel',
            'Rituel du Dimanche 🗓️',
            channelDescription: 'Notifications de planification hebdomadaire',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Rituel du dimanche à $hour:$minute');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 4. Célébration de Montée de Niveau Instantanée (🏆 LEVEL UP)
  static Future<void> showLevelUpNotification({required int newLevel}) async {
    try {
      await _notificationsPlugin.show(
        2001,
        '🏆 FÉLICITATIONS ! NIVEAU $newLevel FRANCHI !',
        'Vous venez de monter au Niveau $newLevel ! Votre discipline de maître porte ses fruits.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'levelup_channel',
            'Célébrations de Niveau 🏆',
            channelDescription: 'Notifications lors d\'un passage de niveau',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
      debugPrint('🎉 [NOTIFICATION LEVEL UP] Niveau $newLevel célébré !');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION LEVEL UP FAIL] $e');
    }
  }

  // 5. Conseil Tactique du Maître Stratège (💡 MENTOR TIP)
  static Future<void> showMentorAdviceNotification({
    required String advice,
    String? goalTitle,
  }) async {
    try {
      final title = goalTitle != null && goalTitle.isNotEmpty
          ? '💡 Conseil du Maître sur « $goalTitle »'
          : '💡 Conseil Tactique du Maître Stratège';

      await _notificationsPlugin.show(
        2002,
        title,
        advice,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'advice_channel',
            'Conseils du Maître 💡',
            channelDescription: 'Astuces et conseils du mentor IA',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
      debugPrint('💡 [NOTIFICATION MENTOR TIP] Conseil envoyé');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION MENTOR TIP FAIL] $e');
    }
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static tz.TZDateTime _nextInstanceOfSundayTime(int hour, int minute) {
    tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
    while (scheduledDate.weekday != DateTime.sunday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  static Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
    debugPrint('🔕 [NOTIFICATIONS] Toutes les notifications annulées');
  }
}

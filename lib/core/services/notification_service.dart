import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

  /// Helper pour charger l'image d'asset de la mascotte sous forme de Bitmap Android
  static Future<ByteArrayAndroidBitmap?> _getBitmapFromAsset(String assetPath) async {
    try {
      final ByteData byteData = await rootBundle.load(assetPath);
      return ByteArrayAndroidBitmap(byteData.buffer.asUint8List());
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION ASSET FAIL] Impossible de charger $assetPath: $e');
      return null;
    }
  }

  // 1. Rappel Quotidien de Maintien de la Série (🔥 20h00)
  static Future<void> scheduleDailyStreakReminder({
    int streakDays = 1,
    int hour = 20,
    int minute = 0,
    bool isEn = false,
  }) async {
    try {
      final assetPath = isEn
          ? 'Assets/Streak_eng.png'
          : 'Assets/goalify_notification_streak.png';
      final streakBitmap = await _getBitmapFromAsset(assetPath);

      final title = isEn
          ? '🔥 Protect your $streakDays-day Streak!'
          : '🔥 Protégez votre Série de $streakDays jour${streakDays > 1 ? 's' : ''} !';

      final body = isEn
          ? 'Complete a step tonight to keep your flame alive and earn +30 XP.'
          : 'Validez une étape ce soir pour conserver votre flamme et gagner +30 XP.';

      await _notificationsPlugin.zonedSchedule(
        1001,
        title,
        body,
        _nextInstanceOfTime(hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'streak_channel',
            'Rappels de Série 🔥',
            channelDescription: 'Notifications pour éviter de perdre votre streak',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: streakBitmap,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Rappel de série à $hour:$minute ($assetPath)');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 2. Rappel Matinal de Focus (🎯 09h00)
  static Future<void> scheduleMorningFocusReminder({
    String goalTitle = '',
    int hour = 9,
    int minute = 0,
    bool isEn = false,
  }) async {
    try {
      final assetPath = isEn
          ? 'Assets/Focus_time_english .png'
          : 'Assets/goalify_notification_focus.png';
      final focusBitmap = await _getBitmapFromAsset(assetPath);

      final defaultTitle = isEn ? 'Your quarterly ambition' : 'Votre ambition du trimestre';
      final currentGoalTitle = goalTitle.isNotEmpty ? goalTitle : defaultTitle;

      final title = isEn ? '🎯 Goalify Morning Focus' : '🎯 Focus Matinal Goalify';
      final body = isEn
          ? 'Take 15 minutes today to make progress on: "$currentGoalTitle"'
          : 'Prenez 15 minutes aujourd\'hui pour progresser sur : « $currentGoalTitle »';

      await _notificationsPlugin.zonedSchedule(
        1002,
        title,
        body,
        _nextInstanceOfTime(hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_channel',
            'Rappels de Focus 🎯',
            channelDescription: 'Notifications matinales pour vos objectifs',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            largeIcon: focusBitmap,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Focus matinal à $hour:$minute ($assetPath)');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 3. Rappel du Dimanche Soir (🗓️ 19h00)
  static Future<void> scheduleSundayResetReminder({
    int hour = 19,
    int minute = 0,
    bool isEn = false,
  }) async {
    try {
      final assetPath = isEn
          ? 'Assets/Focus_time_english .png'
          : 'Assets/goalify_notification_focus.png';
      final sundayBitmap = await _getBitmapFromAsset(assetPath);

      final title = isEn ? '🗓️ Sunday Evening Ritual' : '🗓️ Rituel du Dimanche Soir';
      final body = isEn
          ? 'Now is the perfect time to frame your SMART goals for the week with your Master Mentor.'
          : 'C\'est le moment idéal pour cadrer vos objectifs SMART de la semaine avec le Maître Stratège.';

      await _notificationsPlugin.zonedSchedule(
        1003,
        title,
        body,
        _nextInstanceOfSundayTime(hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'sunday_channel',
            'Rituel du Dimanche 🗓️',
            channelDescription: 'Notifications de planification hebdomadaire',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            largeIcon: sundayBitmap,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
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
  static Future<void> showLevelUpNotification({
    required int newLevel,
    bool isEn = false,
  }) async {
    try {
      final assetPath = isEn
          ? 'Assets/Level_up_eng.png'
          : 'Assets/goalify_notification_victory.png';
      final victoryBitmap = await _getBitmapFromAsset(assetPath);

      final title = isEn
          ? '🏆 CONGRATULATIONS! LEVEL $newLevel REACHED!'
          : '🏆 FÉLICITATIONS ! NIVEAU $newLevel FRANCHI !';

      final body = isEn
          ? 'You reached Level $newLevel! Your master discipline is paying off.'
          : 'Vous venez de monter au Niveau $newLevel ! Votre discipline de maître porte ses fruits.';

      await _notificationsPlugin.show(
        2001,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'levelup_channel',
            'Célébrations de Niveau 🏆',
            channelDescription: 'Notifications lors d\'un passage de niveau',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: victoryBitmap,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
      debugPrint('🎉 [NOTIFICATION LEVEL UP] Niveau $newLevel célébré avec $assetPath !');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION LEVEL UP FAIL] $e');
    }
  }

  // 5. Conseil Tactique du Maître Stratège (💡 MENTOR TIP)
  static Future<void> showMentorAdviceNotification({
    required String advice,
    String? goalTitle,
    bool isEn = false,
  }) async {
    try {
      final mascotBitmap = await _getBitmapFromAsset('Assets/Gardienne chibi à la clé magique.png');

      final title = goalTitle != null && goalTitle.isNotEmpty
          ? (isEn ? '💡 Master Tip on "$goalTitle"' : '💡 Conseil du Maître sur « $goalTitle »')
          : (isEn ? '💡 Master Strategy Tip' : '💡 Conseil Tactique du Maître Stratège');

      await _notificationsPlugin.show(
        2002,
        title,
        advice,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'advice_channel',
            'Conseils du Maître 💡',
            channelDescription: 'Astuces et conseils du mentor IA',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: mascotBitmap,
            styleInformation: BigTextStyleInformation(advice),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
      debugPrint('💡 [NOTIFICATION MENTOR TIP] Conseil envoyé avec avatar latéral');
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

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';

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

  /// 🔔 Vérification et gestion intelligente de la permission avec redirection vers les réglages
  static Future<bool> ensureNotificationPermissionWithSettingsRedirect(
    BuildContext context, {
    bool isEn = false,
  }) async {
    try {
      var status = await Permission.notification.status;

      if (status.isGranted) {
        return true;
      }

      // Demande de permission
      status = await Permission.notification.request();

      if (status.isGranted) {
        return true;
      }

      // Si refusée ou refusée définitivement : Proposer d'ouvrir les paramètres du téléphone
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: ctx.cardColor,
            title: Row(
              children: [
                const Icon(Icons.notifications_active_rounded, color: Color(0xFFF97316), size: 22),
                const SizedBox(width: 8),
                Text(
                  isEn ? 'Notifications Disabled' : 'Notifications Désactivées',
                  style: TextStyle(color: ctx.textColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            content: Text(
              isEn
                  ? 'Notifications are required for streak reminders, morning focus, and free trial alerts. Please enable them in system settings.'
                  : 'Les notifications sont nécessaires pour vos rappels de série, le focus matinal et la fin d\'essai offert. Veuillez les autoriser dans les paramètres.',
              style: TextStyle(color: ctx.subtitleColor, fontSize: 13, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppStrings.cancel(ctx)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await openAppSettings();
                },
                icon: const Icon(Icons.settings_rounded, size: 16),
                label: Text(
                  isEn ? 'Open Settings' : 'Ouvrir les Paramètres',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      }
      return false;
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION PERMISSION ERROR] $e');
      return false;
    }
  }

  /// Utilise un DrawableResourceAndroidBitmap (référence de ressource Android
  /// légère) au lieu d'un ByteArrayAndroidBitmap afin d'éviter le crash
  /// TransactionTooLargeException dans le PendingIntent lors du zonedSchedule.
  static DrawableResourceAndroidBitmap _drawableIcon(String resourceName) =>
      DrawableResourceAndroidBitmap(resourceName);

  /// Choisit automatiquement exactAllowWhileIdle si l'autorisation d'alarmes
  /// exactes est accordée (Android 12+/14+), sinon bascule proprement sur
  /// inexactAllowWhileIdle (compatible Play Store sans USE_EXACT_ALARM).
  static Future<AndroidScheduleMode> _getScheduleMode() async {
    try {
      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        final canExact = await androidImpl.canScheduleExactNotifications();
        if (canExact == true) {
          return AndroidScheduleMode.exactAllowWhileIdle;
        }
        return AndroidScheduleMode.inexactAllowWhileIdle;
      }
    } catch (e) {
      debugPrint('⚠️ [EXACT ALARM CHECK FAIL] $e');
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    final mode = await _getScheduleMode();
    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } on Exception catch (e) {
      if (mode != AndroidScheduleMode.inexactAllowWhileIdle &&
          e.toString().contains('exact_alarms_not_permitted')) {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: matchDateTimeComponents,
        );
      } else {
        rethrow;
      }
    }
  }

  // 1. Rappel de Maintien de la Série avec Heure et Fréquence Personnalisées
  static Future<void> scheduleDailyStreakReminder({
    int streakDays = 1,
    int hour = 20,
    int minute = 0,
    String frequency = 'daily', // 'daily' ou 'every_two_days'
    bool isEn = false,
  }) async {
    try {
      await _notificationsPlugin.cancel(1001);
      for (int i = 0; i < 30; i++) {
        await _notificationsPlugin.cancel(10000 + i);
      }

      final streakIcon = _drawableIcon(isEn ? 'notif_streak_en' : 'notif_streak_fr');

      final title = isEn
          ? '🔥 Protect your $streakDays-day Streak!'
          : '🔥 Protégez votre Série de $streakDays jour${streakDays > 1 ? 's' : ''} !';

      final body = isEn
          ? 'Complete a step today to keep your flame alive and earn +30 XP.'
          : 'Validez une étape aujourd\'hui pour conserver votre flamme et gagner +30 XP.';

      if (frequency == 'every_two_days') {
        tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
        for (int i = 0; i < 15; i++) {
          await _zonedScheduleWithFallback(
            id: 10000 + i,
            title: title,
            body: body,
            scheduledDate: scheduledDate,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'streak_channel',
                'Rappels de Série 🔥',
                channelDescription: 'Notifications de rappel de série tous les 2 jours',
                importance: Importance.high,
                priority: Priority.high,
                largeIcon: streakIcon,
                styleInformation: BigTextStyleInformation(body),
              ),
              iOS: const DarwinNotificationDetails(),
            ),
          );
          scheduledDate = scheduledDate.add(const Duration(days: 2));
        }
        debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Rappel tous les 2 jours à ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}');
      } else {
        await _zonedScheduleWithFallback(
          id: 1001,
          title: title,
          body: body,
          scheduledDate: _nextInstanceOfTime(hour, minute),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'streak_channel',
              'Rappels de Série 🔥',
              channelDescription: 'Notifications quotidiennes pour votre streak',
              importance: Importance.high,
              priority: Priority.high,
              largeIcon: streakIcon,
              styleInformation: BigTextStyleInformation(body),
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          matchDateTimeComponents: DateTimeComponents.time,
        );
        debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Rappel quotidien à ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}');
      }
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
      final focusIcon = _drawableIcon(isEn ? 'notif_focus_en' : 'notif_focus_fr');

      final defaultTitle = isEn ? 'Your quarterly ambition' : 'Votre ambition du trimestre';
      final currentGoalTitle = goalTitle.isNotEmpty ? goalTitle : defaultTitle;

      final title = isEn ? '🎯 Goalify Morning Focus' : '🎯 Focus Matinal Goalify';
      final body = isEn
          ? 'Take 15 minutes today to make progress on: "$currentGoalTitle"'
          : 'Prenez 15 minutes aujourd\'hui pour progresser sur : « $currentGoalTitle »';

      await _zonedScheduleWithFallback(
        id: 1002,
        title: title,
        body: body,
        scheduledDate: _nextInstanceOfTime(hour, minute),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_channel',
            'Rappels de Focus 🎯',
            channelDescription: 'Notifications matinales pour vos objectifs',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            largeIcon: focusIcon,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        matchDateTimeComponents: DateTimeComponents.time,
      );
      debugPrint('⏰ [NOTIFICATION PROGRAMMÉE] Focus matinal à $hour:$minute');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SCHEDULE FAIL] $e');
    }
  }

  // 3. Rappel Obligatoire du Dimanche Soir (🗓️ 20h00)
  static Future<void> scheduleSundayResetReminder({
    int hour = 20, // 20h00 obligatoire
    int minute = 0,
    bool isEn = false,
  }) async {
    try {
      final sundayIcon = _drawableIcon(isEn ? 'notif_focus_en' : 'notif_focus_fr');

      final title = isEn ? '🗓️ Sunday Evening Ritual (8:00 PM)' : '🗓️ Rituel Obligatoire du Dimanche (20h00)';
      final body = isEn
          ? 'Now is the perfect time to frame your SMART goals for the week with your Master Mentor.'
          : 'C\'est le moment idéal pour cadrer vos objectifs SMART de la semaine avec le Maître Stratège.';

      await _zonedScheduleWithFallback(
        id: 1003,
        title: title,
        body: body,
        scheduledDate: _nextInstanceOfSundayTime(20, 0), // 20h00 obligatoire
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'sunday_channel',
            'Rituel du Dimanche 🗓️',
            channelDescription: 'Rappel hebdomadaire obligatoire du dimanche 20h00',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: sundayIcon,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
      debugPrint('⏰ [NOTIFICATION DIMANCHE OBLIGATOIRE] Programmé pour Dimanche à 20:00');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION SUNDAY FAIL] $e');
    }
  }

  // 4. Célébration de Montée de Niveau Instantanée (🏆 LEVEL UP)
  static Future<void> showLevelUpNotification({
    required int newLevel,
    bool isEn = false,
  }) async {
    try {
      final victoryIcon = _drawableIcon(isEn ? 'notif_victory_en' : 'notif_victory_fr');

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
            largeIcon: victoryIcon,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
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
    bool isEn = false,
  }) async {
    try {
      final mascotIcon = _drawableIcon('notif_mascot');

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
            largeIcon: mascotIcon,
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

  // 6. Rappel de Fin d'Essai Gratuit 7 Jours (Programmé à J+5, soit 48h avant la fin)
  static Future<void> scheduleTrialEndingReminder({bool isEn = false}) async {
    try {
      final mascotIcon = _drawableIcon('notif_mascot');

      final title = isEn
          ? '🎁 Your Goalify 7-day free trial is ending soon!'
          : '🎁 Votre essai gratuit Goalify de 7 jours se termine bientôt !';

      final body = isEn
          ? 'Only 48 hours left of your free trial. Keep your momentum going with your Master Mentor!'
          : 'Plus que 48h d\'essai offert. Conservez votre élan et continuez votre progression avec le Maître Stratège !';

      final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(days: 5));

      await _zonedScheduleWithFallback(
        id: 3001,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'trial_channel',
            'Fin d\'essai gratuit 🎁',
            channelDescription: 'Rappel 48h avant la fin de l\'essai offert',
            importance: Importance.high,
            priority: Priority.high,
            largeIcon: mascotIcon,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
      debugPrint('⏰ [NOTIFICATION TRIAL ENDING] Rappel de fin d\'essai programmé à J+5');
    } catch (e) {
      debugPrint('⚠️ [NOTIFICATION TRIAL ENDING FAIL] $e');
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

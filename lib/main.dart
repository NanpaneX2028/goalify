import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/localization/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/state/goal_provider.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation du stockage local SharedPreferences
  final storageService = await StorageService.init();
  final goalProvider = GoalProvider(storageService);
  final themeProvider = ThemeProvider(storageService);
  final localeProvider = LocaleProvider(storageService);

  // Initialisation du service de notifications locales
  await NotificationService.init();
  NotificationService.scheduleDailyStreakReminder(streakDays: goalProvider.user.streakDays);
  NotificationService.scheduleMorningFocusReminder(goalTitle: goalProvider.mainGoal.title);
  NotificationService.scheduleSundayResetReminder();

  // Force l'orientation portrait sur l'écran
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<GoalProvider>.value(value: goalProvider),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
      ],
      child: const GoalifyApp(),
    ),
  );
}

class GoalifyApp extends StatelessWidget {
  const GoalifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, child) {
        return MaterialApp.router(
          title: 'Goalify',
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          locale: localeProvider.getLocale(context),
          themeMode: themeProvider.themeMode, // S'adapte au système par défaut
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: AppColors.background,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.dark,
              surface: const Color(0xFF1E293B),
            ),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
          ),
        );
      },
    );
  }
}

import 'package:go_router/go_router.dart';
import '../../features/splash/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/new_goal/screens/new_goal_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/goals/screens/goal_detail_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/cancel_subscription_screen.dart';
import '../../features/settings/screens/privacy_policy_screen.dart';
import '../../features/settings/screens/terms_of_service_screen.dart';
import '../../features/paywall/screens/paywall_screen.dart';
import '../widgets/hard_paywall_guard.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const HardPaywallGuard(
        child: DashboardScreen(),
      ),
    ),
    GoRoute(
      path: '/create-goal',
      builder: (context, state) => const NewGoalScreen(),
    ),
    GoRoute(
      path: '/goals',
      builder: (context, state) => const HardPaywallGuard(
        child: GoalsScreen(),
      ),
    ),
    GoRoute(
      path: '/goal-detail/:id',
      builder: (context, state) => HardPaywallGuard(
        child: GoalDetailScreen(
          goalId: state.pathParameters['id'] ?? '',
        ),
      ),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const HardPaywallGuard(
        child: ProfileScreen(),
      ),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const HardPaywallGuard(
        child: SettingsScreen(),
      ),
    ),
    GoRoute(
      path: '/cancel-subscription',
      builder: (context, state) => const CancelSubscriptionScreen(),
    ),
    GoRoute(
      path: '/privacy-policy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/terms-of-service',
      builder: (context, state) => const TermsOfServiceScreen(),
    ),
    GoRoute(
      path: '/paywall',
      builder: (context, state) => const PaywallScreen(),
    ),
  ],
);

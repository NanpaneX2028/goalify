import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../state/goal_provider.dart';
import '../theme/app_colors.dart';

class HardPaywallGuard extends StatelessWidget {
  final Widget child;

  const HardPaywallGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final goalProvider = context.watch<GoalProvider>();

    if (!goalProvider.isPremium) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go('/paywall');
        }
      });
      return const Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      );
    }

    return child;
  }
}

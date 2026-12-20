import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../localization/app_strings.dart';
import '../state/goal_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class HardPaywallGuard extends StatelessWidget {
  final Widget child;

  const HardPaywallGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final goalProvider = context.watch<GoalProvider>();
    final isPremium = goalProvider.isPremium;

    if (isPremium) {
      return child;
    }

    // Si non premium : Écran flouté avec overlay de verrouillage et bouton "Débloquer"
    return Stack(
      children: [
        // 1. Contenu de l'écran en arrière-plan (flouté et non interactif)
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: AbsorbPointer(
            child: child,
          ),
        ),

        // 2. Overlay semi-transparent sombre
        Container(
          color: Colors.black.withOpacity(0.65),
          width: double.infinity,
          height: double.infinity,
        ),

        // 3. Carte de verrouillage au premier plan avec bouton "Débloquer"
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1B4B),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.secondary, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.secondary, width: 1.5),
                      ),
                      child: const Center(
                        child: Icon(Icons.lock_rounded, color: AppColors.secondary, size: 30),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.isEn(context) ? 'Feature Locked 🔒' : 'Fonctionnalité Verrouillée 🔒',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      AppStrings.isEn(context)
                          ? 'Unlock unlimited access to your AI Mentor, SMART roadmaps, and all Goalify features.'
                          : 'Débloquez l\'accès illimité à votre Mentor IA, aux feuilles de route SMART et à toutes les fonctionnalités de Goalify.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 4,
                        ),
                        onPressed: () => context.push('/paywall'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star_rounded, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.isEn(context) ? 'Unlock Premium' : 'Débloquer Premium',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

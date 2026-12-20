import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEn = AppStrings.isEn(context);

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: context.borderColor),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: context.textColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          isEn ? 'Terms of Service' : 'Conditions Générales d\'Utilisation',
          style: AppTextStyles.title.copyWith(color: context.textColor, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.borderColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.gavel_rounded, color: AppColors.secondary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Terms of Use & Legal Notice' : 'Conditions d\'Utilisation & Engagement',
                        style: AppTextStyles.title.copyWith(
                          color: context.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        isEn ? 'Last updated: December 2026' : 'Dernière mise à jour : Décembre 2026',
                        style: AppTextStyles.bodySm.copyWith(
                          color: context.subtitleColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          _buildSection(
            context,
            title: isEn ? '1. Acceptance of Terms' : '1. Acceptation des Conditions',
            content: isEn
                ? 'By downloading or using Goalify, you accept these terms of service in full. If you do not agree, please do not use the app.'
                : 'En téléchargeant ou utilisant Goalify, vous acceptez l\'intégralité des présentes conditions générales d\'utilisation.',
          ),

          _buildSection(
            context,
            title: isEn ? '2. Service & Account' : '2. Inscription & Compte',
            content: isEn
                ? 'Goalify is intended for users 13 years of age and older. You are responsible for keeping your login credentials confidential.'
                : 'L\'utilisation est réservée aux personnes de 13 ans et plus. Vous êtes responsable de la confidentialité de vos identifiants.',
          ),

          _buildSection(
            context,
            title: isEn ? '3. AI Mentor Advice' : '3. Accompagnement par l\'IA',
            content: isEn
                ? 'AI Mentor advice is provided for personal motivation and goal structuring only, and does not replace professional medical or legal counsel.'
                : 'Les conseils du Mentor IA sont fournis à titre de motivation personnelle et ne remplacent pas un avis professionnel médical, juridique ou financier.',
          ),

          _buildSection(
            context,
            title: isEn ? '4. Subscriptions & Free Trial' : '4. Abonnements & Essai Gratuit',
            content: isEn
                ? 'Subscribing to the annual plan unlocks a 7-day free trial. Payments are processed securely via Google Play Billing / App Store. Cancel anytime in Google Play Store settings.'
                : 'L\'abonnement annuel inclut un essai gratuit de 7 jours. Les paiements sont gérés de manière sécurisée par Google Play / App Store. Résiliable à tout moment dans le Play Store.',
          ),

          _buildSection(
            context,
            title: isEn ? '5. Restore Purchases' : '5. Restauration des Achats',
            content: isEn
                ? 'You can restore active purchases at any time using the "Restore Purchases" button in the app or paywall.'
                : 'Vous pouvez restaurer vos abonnements actifs à tout moment en cliquant sur le bouton "Restaurer mes achats".',
          ),

          _buildSection(
            context,
            title: isEn ? '6. Support & Contact' : '6. Support & Contact',
            content: isEn
                ? 'For any questions or support requests, contact us at: goalifysmart@gmail.com'
                : 'Pour toute question ou demande de support, contactez-nous à : goalifysmart@gmail.com',
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              isEn ? 'Goalify © 2026 • All Rights Reserved' : 'Goalify © 2026 • Tous droits réservés',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor, fontSize: 11),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required String content}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.title.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: AppTextStyles.bodySm.copyWith(
              color: context.textColor,
              height: 1.45,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

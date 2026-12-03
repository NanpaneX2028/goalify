import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Politique de Confidentialité',
          style: AppTextStyles.title.copyWith(color: context.textColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header Card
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
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: Color(0xFF166534), size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Protection & Conformité RGPD',
                        style: AppTextStyles.title.copyWith(
                          color: context.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Vos données sont chiffrées en AES-256 et ne sont jamais revendues.',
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
            title: '1. Engagement & Vie Privée',
            content: 'La protection de vos données personnelles est une priorité absolue pour Goalify. Nous collectons uniquement les informations nécessaires au fonctionnement du service et à la personnalisation de vos objectifs SMART.',
          ),

          _buildSection(
            context,
            title: '2. Données Collectées',
            content: '• Compte : Pseudonyme et e-mail (chiffré en AES-256-GCM en BDD).\n• Mot de passe : Hashé de façon sécurisée avec bcrypt.\n• Progression : Objectifs, étapes validées, XP et streaks de discipline.\n• Dialogue IA : Échanges transmis de façon chiffrée SSL/TLS sans revente de données.',
          ),

          _buildSection(
            context,
            title: '3. Paiements & Données Bancaires',
            content: 'Goalify ne collecte et ne conserve AUCUNE donnée bancaire. Toutes les transactions d\'abonnement sont traitées directement par Google Play Store et Apple App Store (certifiés PCI-DSS Level 1).',
          ),

          _buildSection(
            context,
            title: '4. Absence de Revente',
            content: 'Vos données personnelles ne sont JAMAIS vendues, louées ou partagées avec des tiers à des fins publicitaires.',
          ),

          _buildSection(
            context,
            title: '5. Vos Droits (RGPD)',
            content: 'Vous disposez d\'un droit d\'accès, de rectification, de portabilité et de suppression définitive de vos données ("Droit à l\'oubli"). Pour exercer vos droits, contactez : privacy@goalify.app.',
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              'Dernière mise à jour : 1er Décembre 2026\nGoalify Inc. • All rights reserved',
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

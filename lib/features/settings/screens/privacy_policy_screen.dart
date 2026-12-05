import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_strings.dart';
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
          AppStrings.privacyPolicy(context),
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
                        AppStrings.privacyHeaderTitle(context),
                        style: AppTextStyles.title.copyWith(
                          color: context.textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        AppStrings.privacyHeaderSub(context),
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
            title: AppStrings.privacySec1Title(context),
            content: AppStrings.privacySec1Body(context),
          ),

          _buildSection(
            context,
            title: AppStrings.privacySec2Title(context),
            content: AppStrings.privacySec2Body(context),
          ),

          _buildSection(
            context,
            title: AppStrings.privacySec3Title(context),
            content: AppStrings.privacySec3Body(context),
          ),

          _buildSection(
            context,
            title: AppStrings.privacySec4Title(context),
            content: AppStrings.privacySec4Body(context),
          ),

          _buildSection(
            context,
            title: AppStrings.privacySec5Title(context),
            content: AppStrings.privacySec5Body(context),
          ),

          const SizedBox(height: 24),

          Center(
            child: Text(
              AppStrings.privacyFooter(context),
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

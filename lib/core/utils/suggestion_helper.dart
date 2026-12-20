import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../widgets/app_toast.dart';
import 'security_utils.dart';

class SuggestionHelper {
  static const String supportEmail = 'goalifysmart@gmail.com';

  /// Ouvre l'application e-mail avec un lien `mailto:` correctement encodé (%20).
  /// Si aucune application e-mail n'est disponible, propose de copier l'adresse
  /// et le message sans jamais afficher un faux succès d'envoi.
  static Future<void> sendSuggestionEmail(
    BuildContext context, {
    required String rawMessage,
    String subject = 'Goalify Suggestion',
    required bool isEn,
  }) async {
    final cleanText = SecurityUtils.sanitizeInput(rawMessage.trim());
    if (cleanText.isEmpty) return;

    // Encoder manuellement avec Uri.encodeComponent pour utiliser %20 au lieu de '+'
    final String encodedQuery =
        'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(cleanText)}';
    final Uri mailUri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: encodedQuery,
    );

    bool launched = false;
    try {
      launched = await launchUrl(mailUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('⚠️ [SUGGESTION EMAIL ERROR] $e');
      launched = false;
    }

    if (!context.mounted) return;

    if (launched) {
      AppToast.showInfo(
        context,
        isEn
            ? 'Email app opened — tap Send to deliver your suggestion!'
            : 'Application e-mail ouverte — appuyez sur Envoyer pour finaliser !',
      );
      return;
    }

    // Aucune app mail disponible (ex: émulateur sans compte mail) :
    // afficher une vraie solution de repli honnête au lieu d'un faux succès.
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: ctx.cardColor,
        title: Row(
          children: [
            const Icon(Icons.mail_outline_rounded, color: AppColors.secondary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isEn ? 'No email app found' : 'Aucune app e-mail trouvée',
                style: TextStyle(
                  color: ctx.textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          isEn
              ? 'We could not open an email app on this device, so your suggestion was not sent yet.\n\nCopy your message and send it to:\n$supportEmail'
              : 'Impossible d\'ouvrir une application e-mail sur cet appareil : votre suggestion n\'a pas encore été envoyée.\n\nCopiez votre message et envoyez-le à :\n$supportEmail',
          style: TextStyle(color: ctx.subtitleColor, fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEn ? 'Close' : 'Fermer'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: '$supportEmail\n\n$subject\n\n$cleanText'),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                AppToast.showSuccess(
                  context,
                  isEn
                      ? 'Email & message copied to clipboard!'
                      : 'Adresse et message copiés dans le presse-papiers !',
                );
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: Text(
              isEn ? 'Copy' : 'Copier',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

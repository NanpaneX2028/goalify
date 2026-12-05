import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ToastType { success, error, info, xp }

class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.success,
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _ToastWidget(
        message: message,
        title: title,
        type: type,
        onDismiss: () {
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    overlay.insert(entry);

    Future.delayed(duration, () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  static void showSuccess(BuildContext context, String message, {String? title}) {
    show(context, message: message, title: title ?? AppStrings.toastSuccess(context), type: ToastType.success);
  }

  static void showXp(BuildContext context, String message, {String? title}) {
    show(context, message: message, title: title ?? AppStrings.toastXp(context), type: ToastType.xp);
  }

  static void showError(BuildContext context, String message, {String? title}) {
    show(context, message: message, title: title ?? AppStrings.toastError(context), type: ToastType.error);
  }

  static void showInfo(BuildContext context, String message, {String? title}) {
    show(context, message: message, title: title ?? AppStrings.toastInfo(context), type: ToastType.info);
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final String? title;
  final ToastType type;
  final VoidCallback onDismiss;

  const _ToastWidget({
    required this.message,
    this.title,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -0.8),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final (Color bgColor, Color borderColor, Color iconColor, String defaultIcon) = switch (widget.type) {
      ToastType.success => (
          isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7),
          const Color(0xFF10B981),
          const Color(0xFF10B981),
          '✅'
        ),
      ToastType.xp => (
          isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7),
          AppColors.secondary,
          AppColors.secondary,
          '⭐'
        ),
      ToastType.error => (
          isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
          AppColors.error,
          AppColors.error,
          '❌'
        ),
      ToastType.info => (
          isDark ? const Color(0xFF1E1B4B) : const Color(0xFFEEF2FF),
          AppColors.accentPurple,
          AppColors.accentPurple,
          '💡'
        ),
    };

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SlideTransition(
            position: _offsetAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.type == ToastType.success)
                        Image.asset('Assets/Badge de validation verte brillante (1).png', width: 28, height: 28)
                      else if (widget.type == ToastType.xp)
                        Image.asset('Assets/Icône de flamme ardente en 3D.png', width: 26, height: 26)
                      else
                        Text(defaultIcon, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.title != null)
                              Text(
                                widget.title!,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: iconColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            Text(
                              widget.message,
                              style: AppTextStyles.bodySm.copyWith(
                                color: isDark ? Colors.white : AppColors.onBackground,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: widget.onDismiss,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: isDark ? Colors.white54 : AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

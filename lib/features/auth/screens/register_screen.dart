import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/services/auth_client_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/state/goal_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/security_utils.dart';
import '../../../core/widgets/app_toast.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final cleanName = SecurityUtils.sanitizeInput(_nameController.text);
      final cleanEmail = SecurityUtils.sanitizeInput(_emailController.text);

      final result = await AuthClientService.register(
        cleanName,
        cleanEmail,
        _passwordController.text,
        isEn: AppStrings.isEnRead(context),
      );

      if (mounted) {
        final goalProvider = context.read<GoalProvider>();
        final storage = await StorageService.init();
        await storage.saveAuthTokens(
          accessToken: result.token,
          refreshToken: result.refreshToken,
        );
        await goalProvider.onUserAuthenticated(result.user, isNewUser: true);

        if (mounted) {
          AppToast.showSuccess(
            context,
            AppStrings.registerSuccessToast(context, result.user.name),
          );
          context.go('/create-goal');
        }
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enterNameMsg = AppStrings.enterNameError(context);
    final enterEmailMsg = AppStrings.enterEmailError(context);
    final invalidEmailMsg = AppStrings.invalidEmailError(context);
    final createPasswordMsg = AppStrings.createPasswordError(context);
    final minPasswordMsg = AppStrings.minRegisterPasswordError(context);

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.15),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'Assets/ICON_2.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    AppStrings.registerTitle(context),
                    style: AppTextStyles.headlineLg.copyWith(
                      color: context.textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    AppStrings.registerSubtitle(context),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: context.subtitleColor,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Champ Nom
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: context.textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.nameLabel(context),
                      labelStyle: TextStyle(color: context.subtitleColor),
                      prefixIcon: Icon(Icons.person_outline, color: context.subtitleColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return enterNameMsg;
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Champ Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: context.textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.emailLabel(context),
                      labelStyle: TextStyle(color: context.subtitleColor),
                      prefixIcon: Icon(Icons.email_outlined, color: context.subtitleColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return enterEmailMsg;
                      if (!val.contains('@')) return invalidEmailMsg;
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Champ Mot de Passe
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: TextStyle(color: context.textColor),
                    decoration: InputDecoration(
                      labelText: AppStrings.passwordLabel(context),
                      labelStyle: TextStyle(color: context.subtitleColor),
                      prefixIcon: Icon(Icons.lock_outline, color: context.subtitleColor),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: context.subtitleColor),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      return SecurityUtils.validatePassword(val, isEn: AppStrings.isEnRead(context));
                    },
                  ),

                  const SizedBox(height: 24),

                  // Bouton Créer mon Compte
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.isDarkMode ? AppColors.accentPurple : AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : _handleRegister,
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              AppStrings.createMyAccount(context),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Lien vers Connexion
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.alreadyHaveAccount(context),
                        style: AppTextStyles.bodySm.copyWith(color: context.subtitleColor),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Text(
                          AppStrings.signIn(context),
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

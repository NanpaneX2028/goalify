class SecurityUtils {
  /// 🔐 1. Politique de Mot de Passe (Simple et robuste : min 6 caractères)
  static String? validatePassword(String? password, {bool isEn = false}) {
    if (password == null || password.isEmpty) {
      return isEn ? 'Please enter a password' : 'Veuillez entrer un mot de passe';
    }

    if (password.length < 6) {
      return isEn
          ? 'Password must be at least 6 characters long'
          : 'Le mot de passe doit contenir au moins 6 caractères';
    }

    return null;
  }

  /// 🛡️ 2. Assainissement contre les Injections SQL (Nom et Email uniquement)
  static String sanitizeInput(String input) {
    if (input.isEmpty) return input;
    String clean = input.trim();

    // Suppression des motifs dangereux d'injection SQL
    clean = clean.replaceAll(RegExp(r"[';]|--|/\*|\*/"), '');
    clean = clean.replaceAll(
      RegExp(r'\b(UNION|SELECT|INSERT|UPDATE|DELETE|DROP|ALTER|EXEC|SCRIPT)\b', caseSensitive: false),
      '',
    );

    return clean;
  }

  /// 🤖 3. Assainissement contre l'Injection de Prompt (Prompt Injection)
  static String sanitizePrompt(String prompt) {
    if (prompt.isEmpty) return prompt;
    String clean = prompt.trim();

    final dangerousPatterns = [
      RegExp(r'ignore\s+(previous|all)\s+instructions', caseSensitive: false),
      RegExp(r'forget\s+(previous|all)\s+instructions', caseSensitive: false),
      RegExp(r'system\s*prompt\s*:', caseSensitive: false),
      RegExp(r'system\s*:', caseSensitive: false),
      RegExp(r'\[admin\]', caseSensitive: false),
      RegExp(r'you\s+are\s+now\s+dan', caseSensitive: false),
      RegExp(r'override\s+mode', caseSensitive: false),
      RegExp(r'act\s+as\s+unfiltered', caseSensitive: false),
    ];

    for (final pattern in dangerousPatterns) {
      clean = clean.replaceAll(pattern, '');
    }

    return sanitizeInput(clean);
  }
}

class AppConfig {
  static const String baseUrl = 'https://goalify-production.up.railway.app';
  static const String apiVersion = '/api/v1';
  static String get apiBaseUrl => '$baseUrl$apiVersion';
}

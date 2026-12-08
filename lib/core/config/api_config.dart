class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.49:8080',
  );

  static String get baseUrl {
    return _override.trim().replaceFirst(RegExp(r'/+$'), '');
  }

  static const Duration requestTimeout = Duration(seconds: 25);
}

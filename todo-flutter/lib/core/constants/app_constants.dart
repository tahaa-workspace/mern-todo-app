  class AppConstants {
  AppConstants._();

  static const String appName = 'Task Manager';
  static const String defaultBaseUrl = 'http://10.0.2.2:8000';
  static const String localhostBaseUrl = 'http://127.0.0.1:8000';

  /// Default Hive box scope until authentication is wired up.
  /// When auth is added, replace with the signed-in user's ID.
  static const String defaultUserScope = 'default';

  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 10);
}

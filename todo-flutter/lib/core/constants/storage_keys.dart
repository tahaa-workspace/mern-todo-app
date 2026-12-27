class StorageKeys {
  StorageKeys._();

  // SharedPreferences keys
  static const String apiBaseUrl = 'api_base_url';
  static const String themeMode = 'theme_mode';
  static const String showCompleted = 'show_completed';
  static const String selectedCategoryId = 'selected_category_id';

  // Hive cache keys
  static const String todosCacheKey = 'todos_json';
  static const String categoriesCacheKey = 'categories_json';
  static const String lastSyncKey = 'last_sync_iso';
}

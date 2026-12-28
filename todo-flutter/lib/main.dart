import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_flutter/core/constants/app_constants.dart';
import 'package:todo_flutter/data/local/hive_cache_service.dart';
import 'package:todo_flutter/data/local/prefs_service.dart';
import 'package:todo_flutter/data/providers/todo_api.dart';
import 'package:todo_flutter/data/repositories/todo_repository.dart';
import 'package:todo_flutter/features/tasks/tasks_controller.dart';

import 'api/firebase_api.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/api_client.dart';
import 'features/tasks/tasks_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseApi().initNotifications();

  final cacheService = HiveCacheService();
  await cacheService.init();

  final prefs = await SharedPreferences.getInstance();
  final prefsService = PrefsService(prefs);

  final apiClient = Get.put(ApiClient());
  final todoApi = Get.put(TodoApi(apiClient));
  final todoRepository = Get.put(TodoRepository(todoApi, cacheService));
  Get.put(prefsService);
  Get.put(TasksController(todoRepository, prefsService));

  runApp(TodoApp(isDarkMode: prefsService.isDarkMode));
}

class TodoApp extends StatelessWidget {
  final bool isDarkMode;

  const TodoApp({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const TasksScreen(),
    );
  }
}

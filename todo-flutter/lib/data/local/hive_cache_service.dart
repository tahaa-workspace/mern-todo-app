import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:todo_flutter/core/constants/storage_keys.dart';

import '../../core/constants/app_constants.dart';
import '../models/todo_model.dart';

class HiveCacheService {
  late Box<String> _box;

  Future<void> init({String userScope = AppConstants.defaultUserScope}) async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>('todo_cache_$userScope');
  }

  Future<void> saveTodos(List<TodoModel> todos) async {
    final jsonList = todos.map((todo) => todo.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _box.put(StorageKeys.todosCacheKey, jsonString);
    await _box.put(StorageKeys.lastSyncKey, DateTime.now().toIso8601String());
    print('box= ${_box.values}');
  }

  List<TodoModel> getCachedTodos() {
    final jsonString = _box.get(StorageKeys.todosCacheKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    final decoded = jsonDecode(jsonString) as List;
    return decoded
        .map(
          (item) => TodoModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  DateTime? get lastSyncAt {
    final raw = _box.get(StorageKeys.lastSyncKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future clearCache() async {
    await _box.clear();
  }
}

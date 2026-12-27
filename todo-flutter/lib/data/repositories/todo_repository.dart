import 'package:todo_flutter/core/utils/error_mapper.dart';
import 'package:todo_flutter/data/local/hive_cache_service.dart';
import 'package:todo_flutter/data/models/todo_model.dart';

import '../providers/todo_api.dart';

class TodosResult {
  final List<TodoModel> todos;
  final bool isOffline;
  final DateTime? lastSyncAt;

  const TodosResult({
    required this.todos,
    required this.isOffline,
    this.lastSyncAt,
  });
}

class TodoRepository {
  final TodoApi _todoApi;
  final HiveCacheService _cache;

  TodoRepository(this._todoApi, this._cache);

  Future<TodosResult> fetchTodos() async {
    try {
      final remoteTodos = await _todoApi.fetchTodos();
      await _cache.saveTodos(remoteTodos);
      return TodosResult(
        todos: remoteTodos,
        isOffline: false,
        lastSyncAt: _cache.lastSyncAt,
      );
    } on AppException catch (e) {
      if (e.isNetworkError) {
        final cached = _cache.getCachedTodos();
        if (cached.isNotEmpty) {
          return TodosResult(
            todos: cached,
            isOffline: true,
            lastSyncAt: _cache.lastSyncAt,
          );
        }
      }
      rethrow;
    }
  }

  Future<TodoModel> createTodo({required String title}) =>
      _todoApi.createTodo(title: title);

  Future<TodoModel> updateTodo({
    required String id,
    String? title,
    bool? completed,
  }) =>
      _todoApi.updateTodo(id: id, title: title, completed: completed);

  Future<void> deleteTodo(String id) => _todoApi.deleteTodo(id);

  Future saveCache(List<TodoModel> todos) => _cache.saveTodos(todos);
}

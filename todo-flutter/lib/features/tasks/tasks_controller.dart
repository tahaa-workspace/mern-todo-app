import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo_flutter/core/utils/error_mapper.dart';
import 'package:todo_flutter/data/local/prefs_service.dart';
import 'package:todo_flutter/data/models/todo_model.dart';
import 'package:todo_flutter/data/repositories/todo_repository.dart';

class TasksController extends GetxController {
  final TodoRepository _repository;
  final PrefsService _prefs;

  TasksController(this._repository, this._prefs);

  final RxList<TodoModel> todos = <TodoModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isOffline = false.obs;
  late final RxBool isDarkMode = _prefs.isDarkMode.obs;
  final RxnString errorMessage = RxnString();

  Future<void> toggleTheme() async {
    final next = !isDarkMode.value;
    isDarkMode.value = next;
    Get.changeThemeMode(next ? ThemeMode.dark : ThemeMode.light);
    await _prefs.setDarkMode(next);
  }



  @override
  void onInit() {
    super.onInit();
    loadTodos();
  }

  Future<void> loadTodos() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final result = await _repository.fetchTodos();
      todos.assignAll(result.todos);
      isOffline.value = result.isOffline;
    } on AppException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unexpected error loading tasks.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addTodo(String title) async {
    if (title.trim().isEmpty) return false;
    isSubmitting.value = true;
    try {
      final created = await _repository.createTodo(title: title.trim());
      todos.insert(0, created);
      isOffline.value = false;
      await _repository.saveCache(todos);
      return true;
    } on AppException catch (e) {
      Get.snackbar('Could not add task', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> toggleTodo(TodoModel todo) async {
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) return;

    try {
      final updated = await _repository.updateTodo(
        id: todo.id,
        completed: !todo.completed,
      );
      todos[index] = updated;
      isOffline.value = false;
      await _repository.saveCache(todos);
    } on AppException catch (e) {
      Get.snackbar('Update failed', e.message);
    }
  }

  Future<bool> updateTodoTitle(TodoModel todo, String newTitle) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return false;

    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) return false;

    isSubmitting.value = true;
    try {
      final updated = await _repository.updateTodo(id: todo.id, title: trimmed);
      todos[index] = updated;
      isOffline.value = false;
      await _repository.saveCache(todos);
      return true;
    } on AppException catch (e) {
      Get.snackbar('Could not update task', e.message);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteTodo(TodoModel todo) async {
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) return;

    final removed = todos.removeAt(index);
    try {
      await _repository.deleteTodo(todo.id);
      isOffline.value = false;
      await _repository.saveCache(todos);
    } on AppException catch (e) {
      todos.insert(index, removed);
      Get.snackbar('Delete failed', e.message);
    }
  }
}

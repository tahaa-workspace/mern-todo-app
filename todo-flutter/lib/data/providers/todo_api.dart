import 'package:dio/dio.dart';
import 'package:todo_flutter/core/constants/api_endpoints.dart';

import '../../core/utils/error_mapper.dart';
import '../models/todo_model.dart';
import 'api_client.dart';

class TodoApi {
  final ApiClient _client;
  TodoApi(this._client);

  Future<List<TodoModel>> fetchTodos() async {
    try {
      final response = await _client.dio.get(ApiEndpoints.todos);
      final list = response.data as List;
      return list
          .map(
            (item) =>
                TodoModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<TodoModel> createTodo({required String title}) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.todos,
        data: {'title': title.trim(), 'completed': false},
      );
      return TodoModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<TodoModel> updateTodo({
    required String id,
    String? title,
    bool? completed,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (title != null) payload['title'] = title.trim();
      if (completed != null) payload['completed'] = completed;
      final response = await _client.dio.put(
        ApiEndpoints.todoById(id),
        data: payload,
      );
      return TodoModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<void> deleteTodo(String id) async {
    try {
      final response = await _client.dio.delete(ApiEndpoints.todoById(id));
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}

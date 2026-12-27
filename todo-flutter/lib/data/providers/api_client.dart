import 'package:dio/dio.dart';
import 'package:todo_flutter/core/constants/app_constants.dart';

class ApiClient {
  final Dio dio;

  ApiClient({String? baseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl ?? AppConstants.defaultBaseUrl,
          connectTimeout: AppConstants.connectTimeout,
          receiveTimeout: AppConstants.receiveTimeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

  /// Later, when we add SharedPreferences, Settings can update this live.
  void updateBaseUrl(String newBaseUrl) {
    dio.options.baseUrl = newBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  }
}


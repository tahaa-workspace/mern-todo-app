class ApiEndpoints {
  ApiEndpoints._();

  static const String todos = '/api/todos';
  static String todoById(String id) => '/api/todos/$id';

  static const String categories = '/api/categories';
  static String categoryById(int id) => '/api/categories/$id';
}

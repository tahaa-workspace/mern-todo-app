class TodoModel {
  final String id;
  final String title;
  final bool completed;

  const TodoModel({
    required this.id,
    required this.title,
    required this.completed,
  });
  factory TodoModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'] ?? '';
    return TodoModel(
      id: rawId.toString(),
      title: json['title'] ?? '',
      completed: json['completed'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'completed': completed,
  };

  // TodoModel copyWith({String? id, String? title, bool? completed}) {
  //   return TodoModel(
  //     id: id ?? this.id,
  //     title: title ?? this.title,
  //     completed: completed ?? this.completed,
  //   );
  // }
}

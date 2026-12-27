import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:todo_flutter/features/tasks/tasks_controller.dart';

import '../../data/models/todo_model.dart';

class TasksScreen extends GetView<TasksController> {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: controller.isDarkMode.value
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
              onPressed: controller.toggleTheme,
              icon: Icon(
                controller.isDarkMode.value
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: controller.loadTodos,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Obx(() {
        return Column(
          children: [
            if (controller.isOffline.value)
              MaterialBanner(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: const Icon(Icons.wifi_off),
                content: const Text('Offline — showing saved tasks'),
                actions: [
                  TextButton(
                    onPressed: controller.loadTodos,
                    child: Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadTodos,
                child: ListView.separated(
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: controller.todos.length,
                  itemBuilder: (context, index) {
                    final todo = controller.todos[index];
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: todo.completed,
                          onChanged: (_) => controller.toggleTodo(todo),
                        ),
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.completed
                                ? TextDecoration.lineThrough
                                : null,
                            color: todo.completed
                                ? Theme.of(context).colorScheme.outline
                                : null,
                          ),
                        ),
                        onTap: () => _showTodoEditor(context, todo: todo),
                        trailing: IconButton(
                          onPressed: () => controller.deleteTodo(todo),
                          icon: Icon(Icons.delete_outline),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTodoEditor(context),
        icon: Icon(Icons.add),
        label: Text('Add Task'),
      ),
    );
  }

  void _showTodoEditor(BuildContext context, {TodoModel? todo}) {
    final textController = TextEditingController(text: todo?.title ?? '');
    final isEditing = todo != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Task' : 'New Task',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              SizedBox(height: 16),
              TextField(
                controller: textController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: 'What needs to be done?',
                ),
                onSubmitted: (_) async {
                  await _submit(sheetContext, textController.text, todo);
                },
              ),
              SizedBox(height: 16),
              Obx(
                () => FilledButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => _submit(sheetContext, textController.text, todo),
                  child: Text(isEditing ? 'Save Changes' : 'Create Task'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future _submit(
    BuildContext sheetContext,
    String title,
    TodoModel? todo,
  ) async {
    final ok = todo == null
        ? await controller.addTodo(title)
        : await controller.updateTodoTitle(todo, title);

    if (ok && sheetContext.mounted) {
      Navigator.of(sheetContext).pop();
    }
  }
}

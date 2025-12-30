import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../widgets/todo_form.dart';

class EditTodoPage extends StatelessWidget {
  final Todo todo;

  const EditTodoPage({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Todo")),
      body: TodoForm(
        initialTodo: todo,
        onSubmit: (updatedTodo) {
          // TODO: update API / state
          Navigator.pop(context, updatedTodo);
        },
        onDelete: () {
          // TODO: delete API / state
          Navigator.pop(context, 'delete');
        },
      ),
    );
  }
}

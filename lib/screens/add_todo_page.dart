import 'package:flutter/material.dart';
import '../widgets/todo_form.dart';

class AddTodoPage extends StatelessWidget {
  const AddTodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Todo")),
      body: TodoForm(
        onSubmit: (todo) {
          // TODO: call API or add to state
          Navigator.pop(context, todo);
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../models/todo_enums.dart';
class TodoForm extends StatefulWidget {
  final Todo? initialTodo;
  final void Function(Todo todo) onSubmit;
  final void Function()? onDelete;

  const TodoForm({
    super.key,
    this.initialTodo,
    required this.onSubmit,
    this.onDelete,
  });

  @override
  State<TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<TodoForm> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;

  late TodoPriority _priority;
  late TodoStatus _status;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();

    _titleCtrl = TextEditingController(
      text: widget.initialTodo?.title ?? '',
    );
    _descCtrl = TextEditingController(
      text: widget.initialTodo?.description ?? '',
    );

    _priority = widget.initialTodo?.priority ?? TodoPriority.medium;
    _status = widget.initialTodo?.status ?? TodoStatus.pending;
    _dueDate = widget.initialTodo?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final todo = Todo(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      dueDate: _dueDate ?? DateTime.now().add(const Duration(days: 1)),
      priority: _priority,
      status: _status,
    );

    widget.onSubmit(todo);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 16),

            // Priority
            Text("Priority"),
            Slider(
              min: 0,
              max: 2,
              divisions: 2,
              value: _priority.index.toDouble(),
              label: _priority.name,
              onChanged: (value) {
                setState(() {
                  _priority = TodoPriority.values[value.toInt()];
                });
              },
            ),
            Text(
              _priority.name.toUpperCase(),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Status (only visible in Edit)
            if (widget.initialTodo != null) ...[
              const Text("Status"),
              DropdownButton<TodoStatus>(
                value: _status,
                isExpanded: true,
                items: TodoStatus.values.map((s) {
                  return DropdownMenuItem(
                    value: s,
                    child: Text(s.name),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
              const SizedBox(height: 16),
            ],

            // Due date
            ElevatedButton(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _dueDate = picked);
                }
              },
              child: Text(
                _dueDate == null
                    ? "Select Due Date"
                    : "Due: ${_dueDate!.toLocal().toString().split(' ')[0]}",
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            ElevatedButton(
              onPressed: _submit,
              child: Text(widget.initialTodo == null
                  ? "Add Todo"
                  : "Update Todo"),
            ),

            // Delete button (only in Edit)
            if (widget.onDelete != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                onPressed: widget.onDelete,
                child: const Text("Delete Todo"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../models/todo_enums.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

enum TodoFormMode { add, edit }

class TodoFormScreen extends StatefulWidget {
  final TodoFormMode mode;
  final Todo? todo;

  const TodoFormScreen({super.key, required this.mode, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  DateTime? _dueDate;
  double _priorityValue = 0;
  TodoStatus _status = TodoStatus.pending;

  @override
  void initState() {
    super.initState();

    // Prefill if editing
    _titleController = TextEditingController(text: widget.todo?.title ?? "");
    _descriptionController = TextEditingController(
      text: widget.todo?.description ?? "",
    );

    _dueDate = widget.todo?.dueDate;
    _priorityValue = widget.todo == null
        ? 0
        : widget.todo!.priority.index.toDouble();
    _status = widget.todo?.status ?? TodoStatus.pending;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.mode == TodoFormMode.edit;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Todo" : "Add Todo")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titleField(),
                  const SizedBox(height: 16),

                  _descriptionField(),
                  const SizedBox(height: 16),

                  _datePicker(),
                  const SizedBox(height: 16),

                  _prioritySlider(),
                  const SizedBox(height: 16),

                  if (isEdit) _statusSelector(),
                  const SizedBox(height: 30),

                  _actionButtons(isEdit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------- Widgets --------

  Widget _titleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(
        labelText: "Title",
        border: OutlineInputBorder(),
      ),
      validator: (v) => v == null || v.isEmpty ? "Required" : null,
    );
  }

  Widget _descriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: "Description",
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _datePicker() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _dueDate == null
                ? "No due date"
                : "Due: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}",
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _dueDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime(2100),
            );
            if (picked != null) setState(() => _dueDate = picked);
          },
          child: const Text("Pick Date"),
        ),
      ],
    );
  }

  Widget _prioritySlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Priority"),
        Slider(
          value: _priorityValue,
          min: 0,
          max: 2,
          divisions: 2,
          label: TodoPriority.values[_priorityValue.toInt()].name,
          onChanged: (v) => setState(() => _priorityValue = v),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text("Low"), Text("Medium"), Text("High")],
        ),
      ],
    );
  }

  Widget _statusSelector() {
    return DropdownButtonFormField<TodoStatus>(
      initialValue: _status,
      decoration: const InputDecoration(
        labelText: "Status",
        border: OutlineInputBorder(),
      ),
      items: TodoStatus.values.map((status) {
        return DropdownMenuItem(value: status, child: Text(status.name));
      }).toList(),
      onChanged: (value) => setState(() => _status = value!),
    );
  }

  Widget _actionButtons(bool isEdit) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _saveTodo,
            child: Text(isEdit ? "Update Todo" : "Add Todo"),
          ),
        ),

        if (isEdit) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 245, 134, 126),
              ),
              onPressed: _deleteTodo,
              child: const Text("Delete Todo"),
            ),
          ),
        ],
      ],
    );
  }

  // -------- Actions --------

  // Import shared_preferences and your api_service

  // ... inside _TodoFormScreenState ...

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate() || _dueDate == null) return;

    final isEdit = widget.mode == TodoFormMode.edit;

    final todoData = Todo(
      id: widget.todo?.id, // Keep ID for updates
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _dueDate!,
      priority: TodoPriority.values[_priorityValue.toInt()],
      status: _status,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      dynamic response;

      if (isEdit) {
        // Calling PUT /todos/123
        response = await ApiService.put(
          '/todos/${widget.todo!.id}',
          todoData.toJson(),
          token: token,
        );
      } else {
        // Calling POST /todos
        response = await ApiService.post(
          '/todos',
          todoData.toJson(),
          token: token,
        );
      }

      if (mounted) {
        final savedTodo = Todo.fromJson(response);
        Navigator.pop(context, savedTodo); // Return the updated Todo to Home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  Future<void> _deleteTodo() async {
    if (widget.todo?.id == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // Calling DELETE /todos/123
      await ApiService.delete('/todos/${widget.todo!.id}', token: token);

      if (mounted) {
        Navigator.pop(context, "DELETE"); // Tell Home Screen to remove it
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
      }
    }
  }
}

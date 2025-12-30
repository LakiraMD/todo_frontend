import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Add this
import '../widgets/todo_card.dart';
import '../models/todo_enums.dart';
import '../screens/todo_form_screen.dart';
import '../models/todo.dart';
import '../services/api_service.dart'; // Add this

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 1. Start with an empty list and a loading flag
  List<Todo> todos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTodos(); // 2. Call fetch when the screen loads
  }

  Future<void> fetchTodos() async {
    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // 3. Use your updated ApiService
      final response = await ApiService.get('/todos', token: token);

      if (response is List) {
        setState(() {
          // Assuming your Todo model has a fromJson/fromMap constructor
          todos = response.map((data) => Todo.fromJson(data)).toList();
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error fetching todos: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load todos: $e")),
        );
      }
    }
  }

  TodoStatus nextStatus(TodoStatus current) {
    switch (current) {
      case TodoStatus.pending: return TodoStatus.inProgress;
      case TodoStatus.inProgress: return TodoStatus.completed;
      case TodoStatus.completed: return TodoStatus.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchTodos,
          )
        ],
      ),
      // 4. Show spinner while loading, or a message if empty
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : todos.isEmpty 
          ? const Center(child: Text("No tasks found!"))
          : LayoutBuilder(
              builder: (context, constraints) {
                double width = constraints.maxWidth;
                int crossAxisCount = width >= 1200 ? 3 : (width >= 800 ? 2 : 1);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 2,
                      ),
                      itemCount: todos.length,
                      itemBuilder: (context, index) {
                        final todo = todos[index];
                        return TodoCard(
                          title: todo.title,
                          description: todo.description,
                          status: todo.status,
                          priority: todo.priority,
                          dueDate: todo.dueDate.toString().split(' ')[0], // Cleaner date
                          onStatusTap: () {
                            setState(() {
                              todo.status = nextStatus(todo.status);
                            });
                            // Optional: Call an API update here to save status
                          },
                          onEdit: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TodoFormScreen(
                                  mode: TodoFormMode.edit,
                                  todo: todo,
                                ),
                              ),
                            );

                            if (result == "DELETE") {
                              setState(() => todos.remove(todo));
                            } else if (result is Todo) {
                              setState(() {
                                // Sync local state with result from form
                                int idx = todos.indexOf(todo);
                                todos[idx] = result;
                              });
                            }
                          },
                        );
                      },
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TodoFormScreen(mode: TodoFormMode.add),
            ),
          );

          if (result is Todo) {
            setState(() => todos.add(result));
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
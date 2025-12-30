import 'todo_enums.dart';

class Todo {
  // id is optional because new todos don't have one until saved in the DB
  final String? id; 
  String title;
  String description;
  DateTime dueDate;
  TodoPriority priority;
  TodoStatus status;

  Todo({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.status,
  });

  /// CONVERT FROM JSON (API -> Flutter)
  /// This takes the Map from your Express/Prisma backend and creates a Todo object.
  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id']?.toString(), // Prisma IDs are often strings or ints
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      // Parses the ISO8601 string from the database back into a DateTime object
      dueDate: json['dueDate'] != null 
          ? DateTime.parse(json['dueDate']) 
          : DateTime.now(),
      // Maps the string from DB (e.g. "HIGH") to your Flutter Enum
      priority: TodoPriority.values.firstWhere(
        (e) => e.name == json['priority']?.toString().toLowerCase(),
        orElse: () => TodoPriority.medium,
      ),
      // Maps the string from DB (e.g. "PENDING") to your Flutter Enum
      status: TodoStatus.values.firstWhere(
        (e) => e.name == json['status']?.toString().toLowerCase(),
        orElse: () => TodoStatus.pending,
      ),
    );
  }

  /// CONVERT TO JSON (Flutter -> API)
  /// This turns your Todo object into a Map so it can be sent in an HTTP body.
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(), // Servers prefer ISO strings
      'priority': priority.name.toUpperCase(),           // Sends "LOW", "MEDIUM", or "HIGH"
      'status': status.name.toUpperCase(),               // Sends "PENDING", "IN_PROGRESS", or "COMPLETED"
    };
  }
}
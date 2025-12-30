import 'package:flutter/material.dart';
import '../models/todo_enums.dart';
import 'package:intl/intl.dart';

String formatDate(DateTime date) {
  return DateFormat('yyyy-MM-dd').format(date);
}

class TodoCard extends StatelessWidget {
  final String title;
  final String description;
  final TodoStatus status;
  final TodoPriority priority;
  final String dueDate;
  final VoidCallback onStatusTap;
  final VoidCallback onEdit;

  const TodoCard({
    super.key,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.dueDate,
    required this.onStatusTap,
    required this.onEdit,
  });

  Color get priorityColor {
    switch (priority) {
      case TodoPriority.high:
        return Colors.red;
      case TodoPriority.medium:
        return Colors.orange;
      case TodoPriority.low:
        return Colors.green;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case TodoStatus.pending:
        return Icons.radio_button_unchecked;
      case TodoStatus.inProgress:
        return Icons.timelapse;
      case TodoStatus.completed:
        return Icons.check_circle;
    }
  }

  String get statusText {
    switch (status) {
      case TodoStatus.pending:
        return "Pending";
      case TodoStatus.inProgress:
        return "In Progress";
      case TodoStatus.completed:
        return "Completed";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔹 Row 1 – Status, Title, Edit
                Row(
                  children: [
                    IconButton(
                      onPressed: onStatusTap,
                      icon: Icon(statusIcon, color: Colors.blue),
                    ),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(onPressed: onEdit, icon: const Icon(Icons.edit)),
                  ],
                ),

                /// 🔹 Row 2 – Description
                Text(
                  description,
                  style: const TextStyle(color: Colors.black54),
                ),

                const SizedBox(height: 12),

                /// 🔹 Row 3 – Priority, Due Date, Status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        priority.name.toUpperCase(),
                        style: TextStyle(
                          color: priorityColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text("📅 $dueDate"),
                    ),

                    const Spacer(),

                    Text(
                      statusText,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

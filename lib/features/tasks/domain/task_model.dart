import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  String get firestoreValue => name;

  static TaskPriority fromString(String? value) {
    switch (value) {
      case 'low':
        return TaskPriority.low;
      case 'high':
        return TaskPriority.high;
      case 'medium':
      default:
        return TaskPriority.medium;
    }
  }
}

enum TaskPriorityFilter {
  all,
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case TaskPriorityFilter.all:
        return 'All';
      case TaskPriorityFilter.low:
        return 'Low';
      case TaskPriorityFilter.medium:
        return 'Medium';
      case TaskPriorityFilter.high:
        return 'High';
    }
  }
}

enum TaskStatusFilter {
  all,
  incomplete,
  completed;

  String get label {
    switch (this) {
      case TaskStatusFilter.all:
        return 'All';
      case TaskStatusFilter.incomplete:
        return 'Incomplete';
      case TaskStatusFilter.completed:
        return 'Completed';
    }
  }
}

/// Represents a user's task stored in Firestore at `users/{uid}/tasks/{taskId}`.
class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.completed,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool completed;
  final DateTime createdAt;

  factory TaskModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final dueTimestamp = data['dueDate'] as Timestamp?;
    final createdTimestamp = data['createdAt'] as Timestamp?;

    return TaskModel(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      dueDate: dueTimestamp?.toDate() ?? DateTime.now(),
      priority: TaskPriority.fromString(data['priority'] as String?),
      completed: (data['completed'] as bool?) ?? false,
      createdAt: createdTimestamp?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority.firestoreValue,
      'completed': completed,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? completed,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// A named section of tasks such as "Today", "Tomorrow", or "This week".
class TaskSection {
  const TaskSection({
    required this.title,
    required this.tasks,
  });

  final String title;
  final List<TaskModel> tasks;
}

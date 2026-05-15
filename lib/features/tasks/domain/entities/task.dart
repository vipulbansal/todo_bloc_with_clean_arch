import 'package:equatable/equatable.dart';

enum TaskPriority { low, medium, high }

class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.dueDate,
    this.reminderDate,
    this.isCompleted = false,
    this.isArchived = false,
    this.priority = TaskPriority.medium,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String? description;
  final String? category;
  final DateTime? dueDate;
  final DateTime? reminderDate;
  final bool isCompleted;
  final bool isArchived;
  final TaskPriority priority;
  final DateTime createdAt;

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? dueDate,
    DateTime? reminderDate,
    bool? isCompleted,
    bool? isArchived,
    TaskPriority? priority,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      reminderDate: reminderDate ?? this.reminderDate,
      isCompleted: isCompleted ?? this.isCompleted,
      isArchived: isArchived ?? this.isArchived,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        description,
        category,
        dueDate,
        reminderDate,
        isCompleted,
        isArchived,
        priority,
        createdAt,
      ];
}

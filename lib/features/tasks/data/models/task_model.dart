import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.category,
    super.dueDate,
    super.reminderDate,
    required super.isCompleted,
    required super.isArchived,
    required super.priority,
    required super.createdAt,
  });

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category,
      dueDate: task.dueDate,
      reminderDate: task.reminderDate,
      isCompleted: task.isCompleted,
      isArchived: task.isArchived,
      priority: task.priority,
      createdAt: task.createdAt,
    );
  }

  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      dueDate: map['dueDate'] == null
          ? null
          : DateTime.parse(map['dueDate'] as String),
      reminderDate: map['reminderDate'] == null
          ? null
          : DateTime.parse(map['reminderDate'] as String),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
      isArchived: (map['isArchived'] as bool?) ?? false,
      priority: TaskPriority.values.byName(
        (map['priority'] as String?) ?? TaskPriority.medium.name,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'dueDate': dueDate?.toIso8601String(),
      'reminderDate': reminderDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'isArchived': isArchived,
      'priority': priority.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

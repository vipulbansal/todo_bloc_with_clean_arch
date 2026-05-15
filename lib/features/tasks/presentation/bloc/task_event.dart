part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class TasksRequested extends TaskEvent {
  const TasksRequested();
}

class TaskCreateRequested extends TaskEvent {
  const TaskCreateRequested({
    required this.title,
    this.description,
    this.category,
    this.dueDate,
    this.reminderDate,
    this.priority = TaskPriority.medium,
  });

  final String title;
  final String? description;
  final String? category;
  final DateTime? dueDate;
  final DateTime? reminderDate;
  final TaskPriority priority;

  @override
  List<Object?> get props => <Object?>[
        title,
        description,
        category,
        dueDate,
        reminderDate,
        priority,
      ];
}

class TaskUpdateRequested extends TaskEvent {
  const TaskUpdateRequested({required this.task});

  final Task task;

  @override
  List<Object?> get props => <Object?>[task];
}

class TaskDeleteRequested extends TaskEvent {
  const TaskDeleteRequested({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => <Object?>[taskId];
}

class TaskSearchQueryChanged extends TaskEvent {
  const TaskSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

class TaskFilterChanged extends TaskEvent {
  const TaskFilterChanged(this.filter);

  final TaskFilter filter;

  @override
  List<Object?> get props => <Object?>[filter];
}

class TaskSortChanged extends TaskEvent {
  const TaskSortChanged(this.sort);

  final TaskSort sort;

  @override
  List<Object?> get props => <Object?>[sort];
}

class TaskCompletionToggledRequested extends TaskEvent {
  const TaskCompletionToggledRequested({
    required this.task,
    required this.isCompleted,
  });

  final Task task;
  final bool isCompleted;

  @override
  List<Object?> get props => <Object?>[task, isCompleted];
}

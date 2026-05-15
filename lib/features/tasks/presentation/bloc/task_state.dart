part of 'task_bloc.dart';

sealed class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => <Object?>[];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskLoaded extends TaskState {
  const TaskLoaded({
    required this.tasks,
    required this.searchQuery,
    required this.activeFilter,
    required this.activeSort,
  });

  final List<Task> tasks;
  final String searchQuery;
  final TaskFilter activeFilter;
  final TaskSort activeSort;

  @override
  List<Object?> get props => <Object?>[tasks, searchQuery, activeFilter, activeSort];
}

class TaskOperationFailure extends TaskState {
  const TaskOperationFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

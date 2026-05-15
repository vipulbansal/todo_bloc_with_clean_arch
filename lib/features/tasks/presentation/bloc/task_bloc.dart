import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/add_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/search_tasks.dart';
import '../../domain/usecases/update_task.dart';

part 'task_event.dart';
part 'task_state.dart';

enum TaskFilter { all, pending, completed, dueToday, overdue, archived }

enum TaskSort {
  newestFirst,
  oldestFirst,
  dueDate,
  priority,
  alphabetical,
  manual,
}

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc(
    this._getTasks,
    this._searchTasks,
    this._addTask,
    this._updateTask,
    this._deleteTask,
    this._notificationService,
  ) : super(const TaskInitial()) {
    on<TasksRequested>(_onTasksRequested);
    on<TaskSearchQueryChanged>(_onTaskSearchQueryChanged);
    on<TaskFilterChanged>(_onTaskFilterChanged);
    on<TaskSortChanged>(_onTaskSortChanged);
    on<TaskCreateRequested>(_onTaskCreateRequested);
    on<TaskUpdateRequested>(_onTaskUpdateRequested);
    on<TaskDeleteRequested>(_onTaskDeleteRequested);
    on<TaskCompletionToggledRequested>(_onTaskCompletionToggledRequested);
  }

  final GetTasks _getTasks;
  final SearchTasks _searchTasks;
  final AddTask _addTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final NotificationService _notificationService;
  String _searchQuery = '';
  TaskFilter _activeFilter = TaskFilter.all;
  TaskSort _activeSort = TaskSort.newestFirst;

  Future<void> _onTasksRequested(
    TasksRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());
    try {
      final List<Task> tasks =
          _searchQuery.isEmpty
              ? await _getTasks()
              : await _searchTasks(_searchQuery);
      emit(
        TaskLoaded(
          tasks: _applySort(_applyFilter(tasks, _activeFilter), _activeSort),
          searchQuery: _searchQuery,
          activeFilter: _activeFilter,
          activeSort: _activeSort,
        ),
      );
    } on LocalStorageException catch (error) {
      emit(TaskOperationFailure(error.message));
    } catch (_) {
      emit(const TaskOperationFailure('Unable to load tasks.'));
    }
  }

  Future<void> _onTaskSearchQueryChanged(
    TaskSearchQueryChanged event,
    Emitter<TaskState> emit,
  ) async {
    _searchQuery = event.query.trim();
    add(const TasksRequested());
  }

  Future<void> _onTaskFilterChanged(
    TaskFilterChanged event,
    Emitter<TaskState> emit,
  ) async {
    _activeFilter = event.filter;
    add(const TasksRequested());
  }

  Future<void> _onTaskSortChanged(
    TaskSortChanged event,
    Emitter<TaskState> emit,
  ) async {
    _activeSort = event.sort;
    add(const TasksRequested());
  }

  Future<void> _onTaskCreateRequested(
    TaskCreateRequested event,
    Emitter<TaskState> emit,
  ) async {
    final String title = event.title.trim();
    if (title.isEmpty) {
      emit(const TaskOperationFailure('Task title cannot be empty.'));
      return;
    }

    try {
      final Task task = Task(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        description: event.description?.trim(),
        category: event.category?.trim(),
        dueDate: event.dueDate,
        reminderDate: event.reminderDate,
        priority: event.priority,
        createdAt: DateTime.now(),
      );

      await _addTask(task);
      await _syncTaskReminder(task);
      add(const TasksRequested());
    } on LocalStorageException catch (error) {
      emit(TaskOperationFailure(error.message));
    } catch (_) {
      emit(const TaskOperationFailure('Unable to create task.'));
    }
  }

  Future<void> _onTaskUpdateRequested(
    TaskUpdateRequested event,
    Emitter<TaskState> emit,
  ) async {
    final String title = event.task.title.trim();
    if (title.isEmpty) {
      emit(const TaskOperationFailure('Task title cannot be empty.'));
      return;
    }

    try {
      await _updateTask(event.task);
      await _syncTaskReminder(event.task);
      add(const TasksRequested());
    } on LocalStorageException catch (error) {
      emit(TaskOperationFailure(error.message));
    } catch (_) {
      emit(const TaskOperationFailure('Unable to update task.'));
    }
  }

  Future<void> _onTaskDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _cancelTaskReminder(event.taskId);
      await _deleteTask(event.taskId);
      add(const TasksRequested());
    } on LocalStorageException catch (error) {
      emit(TaskOperationFailure(error.message));
    } catch (_) {
      emit(const TaskOperationFailure('Unable to delete task.'));
    }
  }

  Future<void> _onTaskCompletionToggledRequested(
    TaskCompletionToggledRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final Task updatedTask = event.task.copyWith(
        isCompleted: event.isCompleted,
      );
      await _updateTask(updatedTask);
      if (updatedTask.isCompleted) {
        await _cancelTaskReminder(updatedTask.id);
      } else {
        await _syncTaskReminder(updatedTask);
      }
      add(const TasksRequested());
    } on LocalStorageException catch (error) {
      emit(TaskOperationFailure(error.message));
    } catch (_) {
      emit(const TaskOperationFailure('Unable to update task status.'));
    }
  }

  List<Task> _applyFilter(List<Task> tasks, TaskFilter filter) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime tomorrow = today.add(const Duration(days: 1));

    return tasks.where((Task task) {
      switch (filter) {
        case TaskFilter.all:
          return !task.isArchived;
        case TaskFilter.pending:
          return !task.isArchived && !task.isCompleted;
        case TaskFilter.completed:
          return !task.isArchived && task.isCompleted;
        case TaskFilter.dueToday:
          return !task.isArchived &&
              !task.isCompleted &&
              task.dueDate != null &&
              !task.dueDate!.isBefore(today) &&
              task.dueDate!.isBefore(tomorrow);
        case TaskFilter.overdue:
          return !task.isArchived &&
              !task.isCompleted &&
              task.dueDate != null &&
              !task.dueDate!.isAfter(now);
        case TaskFilter.archived:
          return task.isArchived;
      }
    }).toList();
  }

  List<Task> _applySort(List<Task> tasks, TaskSort sort) {
    final List<Task> sorted = List<Task>.from(tasks);
    switch (sort) {
      case TaskSort.newestFirst:
        sorted.sort((Task a, Task b) => b.createdAt.compareTo(a.createdAt));
        return sorted;
      case TaskSort.oldestFirst:
        sorted.sort((Task a, Task b) => a.createdAt.compareTo(b.createdAt));
        return sorted;
      case TaskSort.dueDate:
        sorted.sort((Task a, Task b) {
          final DateTime? dueA = a.dueDate;
          final DateTime? dueB = b.dueDate;
          if (dueA == null && dueB == null) {
            return 0;
          }
          if (dueA == null) {
            return 1;
          }
          if (dueB == null) {
            return -1;
          }
          return dueA.compareTo(dueB);
        });
        return sorted;
      case TaskSort.priority:
        int rank(TaskPriority priority) {
          switch (priority) {
            case TaskPriority.high:
              return 0;
            case TaskPriority.medium:
              return 1;
            case TaskPriority.low:
              return 2;
          }
        }

        sorted.sort(
          (Task a, Task b) => rank(a.priority).compareTo(rank(b.priority)),
        );
        return sorted;
      case TaskSort.alphabetical:
        sorted.sort(
          (Task a, Task b) =>
              a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        return sorted;
      case TaskSort.manual:
        // Preserve datasource order for manual mode.
        return sorted;
    }
  }

  Future<void> _syncTaskReminder(Task task) async {
    try {
      await _notificationService.scheduleTaskReminder(task);
    } catch (_) {
      // Notification issues should not block task persistence.
    }
  }

  Future<void> _cancelTaskReminder(String taskId) async {
    try {
      await _notificationService.cancelTaskReminder(taskId);
    } catch (_) {
      // Notification cancellation failures should not block task operations.
    }
  }
}

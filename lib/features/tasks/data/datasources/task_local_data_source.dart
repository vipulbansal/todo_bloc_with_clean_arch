import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<List<TaskModel>> searchTasks(String query);
  Future<void> addTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId);
}

@LazySingleton(as: TaskLocalDataSource)
class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  const TaskLocalDataSourceImpl();

  Box<dynamic> get _tasksBox => Hive.box<dynamic>(AppConstants.tasksBoxName);

  @override
  Future<void> addTask(TaskModel task) async {
    try {
      await _tasksBox.put(task.id, task.toMap());
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      return _tasksBox.values
          .map((dynamic rawTask) {
            return TaskModel.fromMap(rawTask as Map<dynamic, dynamic>);
          })
          .toList();
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  @override
  Future<List<TaskModel>> searchTasks(String query) async {
    try {
      final String normalizedQuery = query.trim().toLowerCase();
      final List<TaskModel> tasks = _tasksBox.values
          .map((dynamic rawTask) {
            return TaskModel.fromMap(rawTask as Map<dynamic, dynamic>);
          })
          .where((TaskModel task) {
            if (normalizedQuery.isEmpty) {
              return true;
            }
            final String title = task.title.toLowerCase();
            final String description = (task.description ?? '').toLowerCase();
            final String category = (task.category ?? '').toLowerCase();
            return title.contains(normalizedQuery) ||
                description.contains(normalizedQuery) ||
                category.contains(normalizedQuery);
          })
          .toList();
      return tasks;
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    try {
      await _tasksBox.put(task.id, task.toMap());
    } catch (_) {
      throw const LocalStorageException();
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _tasksBox.delete(taskId);
    } catch (_) {
      throw const LocalStorageException();
    }
  }
}

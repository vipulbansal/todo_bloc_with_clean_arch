import 'package:injectable/injectable.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../models/task_model.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this.localDataSource);

  final TaskLocalDataSource localDataSource;

  @override
  Future<void> addTask(Task task) {
    return localDataSource.addTask(TaskModel.fromEntity(task));
  }

  @override
  Future<List<Task>> getTasks() {
    return localDataSource.getTasks();
  }

  @override
  Future<List<Task>> searchTasks(String query) {
    return localDataSource.searchTasks(query);
  }

  @override
  Future<void> updateTask(Task task) {
    return localDataSource.updateTask(TaskModel.fromEntity(task));
  }

  @override
  Future<void> deleteTask(String taskId) {
    return localDataSource.deleteTask(taskId);
  }
}

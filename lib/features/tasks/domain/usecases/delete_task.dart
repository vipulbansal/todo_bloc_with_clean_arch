import 'package:injectable/injectable.dart';

import '../repositories/task_repository.dart';

@lazySingleton
class DeleteTask {
  const DeleteTask(this.repository);

  final TaskRepository repository;

  Future<void> call(String taskId) {
    return repository.deleteTask(taskId);
  }
}

import 'package:injectable/injectable.dart';

import '../entities/task.dart';
import '../repositories/task_repository.dart';

@lazySingleton
class UpdateTask {
  const UpdateTask(this.repository);

  final TaskRepository repository;

  Future<void> call(Task task) {
    return repository.updateTask(task);
  }
}

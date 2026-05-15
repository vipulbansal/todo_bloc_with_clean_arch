import 'package:injectable/injectable.dart';

import '../entities/task.dart';
import '../repositories/task_repository.dart';

@lazySingleton
class AddTask {
  const AddTask(this.repository);

  final TaskRepository repository;

  Future<void> call(Task task) {
    return repository.addTask(task);
  }
}

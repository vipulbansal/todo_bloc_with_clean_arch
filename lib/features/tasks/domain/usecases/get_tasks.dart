import 'package:injectable/injectable.dart';

import '../entities/task.dart';
import '../repositories/task_repository.dart';

@lazySingleton
class GetTasks {
  const GetTasks(this.repository);

  final TaskRepository repository;

  Future<List<Task>> call() {
    return repository.getTasks();
  }
}

import 'package:injectable/injectable.dart';

import '../entities/task.dart';
import '../repositories/task_repository.dart';

@lazySingleton
class SearchTasks {
  const SearchTasks(this.repository);

  final TaskRepository repository;

  Future<List<Task>> call(String query) {
    return repository.searchTasks(query);
  }
}

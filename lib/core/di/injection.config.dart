// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/tasks/data/datasources/task_local_data_source.dart'
    as _i505;
import '../../features/tasks/data/repositories/task_repository_impl.dart'
    as _i20;
import '../../features/tasks/domain/repositories/task_repository.dart' as _i148;
import '../../features/tasks/domain/usecases/add_task.dart' as _i793;
import '../../features/tasks/domain/usecases/delete_task.dart' as _i840;
import '../../features/tasks/domain/usecases/get_tasks.dart' as _i517;
import '../../features/tasks/domain/usecases/search_tasks.dart' as _i338;
import '../../features/tasks/domain/usecases/update_task.dart' as _i739;
import '../../features/tasks/presentation/bloc/task_bloc.dart' as _i841;
import '../notifications/notification_service.dart' as _i229;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt initGetIt({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i229.NotificationService>(
      () => _i229.NotificationService(),
    );
    gh.lazySingleton<_i505.TaskLocalDataSource>(
      () => const _i505.TaskLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i148.TaskRepository>(
      () => _i20.TaskRepositoryImpl(gh<_i505.TaskLocalDataSource>()),
    );
    gh.lazySingleton<_i793.AddTask>(
      () => _i793.AddTask(gh<_i148.TaskRepository>()),
    );
    gh.lazySingleton<_i840.DeleteTask>(
      () => _i840.DeleteTask(gh<_i148.TaskRepository>()),
    );
    gh.lazySingleton<_i517.GetTasks>(
      () => _i517.GetTasks(gh<_i148.TaskRepository>()),
    );
    gh.lazySingleton<_i338.SearchTasks>(
      () => _i338.SearchTasks(gh<_i148.TaskRepository>()),
    );
    gh.lazySingleton<_i739.UpdateTask>(
      () => _i739.UpdateTask(gh<_i148.TaskRepository>()),
    );
    gh.factory<_i841.TaskBloc>(
      () => _i841.TaskBloc(
        gh<_i517.GetTasks>(),
        gh<_i338.SearchTasks>(),
        gh<_i793.AddTask>(),
        gh<_i739.UpdateTask>(),
        gh<_i840.DeleteTask>(),
        gh<_i229.NotificationService>(),
      ),
    );
    return this;
  }
}

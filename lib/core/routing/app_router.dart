import 'package:go_router/go_router.dart';

import '../../features/tasks/presentation/pages/task_detail_page.dart';
import '../../features/tasks/presentation/pages/tasks_page.dart';

class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'tasks',
        builder: (context, state) => const TasksPage(),
      ),
      GoRoute(
        path: '/task-detail',
        name: 'task-detail',
        builder: (context, state) {
          final TaskDetailRouteData routeData =
              state.extra! as TaskDetailRouteData;
          return TaskDetailPage(
            task: routeData.task,
            onTaskUpdated: routeData.onTaskUpdated,
            onTaskDeleted: routeData.onTaskDeleted,
          );
        },
      ),
    ],
  );
}

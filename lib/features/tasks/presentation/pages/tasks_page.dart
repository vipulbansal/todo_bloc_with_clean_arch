import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import 'task_detail_page.dart';
import '../widgets/task_create_form.dart';
import '../widgets/task_filter_bar.dart';
import '../widgets/task_list_section.dart';
import '../widgets/task_search_bar.dart';
import '../widgets/task_sort_selector.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool _pendingTaskResetTriggered = false;

  Future<void> _openCreateTaskSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return BlocProvider.value(
          value: context.read<TaskBloc>(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: true,
            body: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: 16,
                ),
                child: TaskCreateForm(
                  sheetTitle: 'Create Task',
                  submitLabel: 'Add Task',
                  onSubmit: (TaskFormInput input) {
                    context.read<TaskBloc>().add(
                          TaskCreateRequested(
                            title: input.title,
                            description: input.description,
                            category: input.category,
                            dueDate: input.dueDate,
                            reminderDate: input.reminderDate,
                            priority: input.priority,
                          ),
                        );
                  },
                  onCreated: () => Navigator.of(sheetContext).pop(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openTaskDetailFromPage(BuildContext context, Task task) {
    context.pushNamed(
      'task-detail',
      extra: TaskDetailRouteData(
        task: task,
        onTaskUpdated: (Task updatedTask) {
          context.read<TaskBloc>().add(TaskUpdateRequested(task: updatedTask));
        },
        onTaskDeleted: (String taskId) {
          context.read<TaskBloc>().add(TaskDeleteRequested(taskId: taskId));
        },
      ),
    );
  }

  void _handlePendingNotificationNavigation(
    BuildContext context,
    TaskLoaded state,
  ) {
    final NotificationService notificationService = getIt<NotificationService>();
    final String? pendingTaskId = notificationService.pendingTaskId;
    if (pendingTaskId == null) {
      _pendingTaskResetTriggered = false;
      return;
    }

    final Task? task = state.tasks
        .where((Task item) => item.id == pendingTaskId)
        .cast<Task?>()
        .firstWhere((Task? item) => item != null, orElse: () => null);

    if (task != null) {
      notificationService.clearPendingTaskId();
      _pendingTaskResetTriggered = false;
      _openTaskDetailFromPage(context, task);
      return;
    }

    if (_pendingTaskResetTriggered) {
      return;
    }

    if (state.searchQuery.isNotEmpty || state.activeFilter != TaskFilter.all) {
      _pendingTaskResetTriggered = true;
      context.read<TaskBloc>().add(const TaskSearchQueryChanged(''));
      context.read<TaskBloc>().add(const TaskFilterChanged(TaskFilter.all));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskBloc>(
      create: (_) => getIt<TaskBloc>()..add(const TasksRequested()),
      child: BlocListener<TaskBloc, TaskState>(
        listener: (BuildContext context, TaskState state) {
          if (state is TaskLoaded) {
            _handlePendingNotificationNavigation(context, state);
          }
        },
        child: Builder(
          builder: (BuildContext pageContext) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Tasks'),
                centerTitle: true,
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: const <Widget>[
                      TaskSearchBar(),
                      SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TaskSortSelector(),
                      ),
                      SizedBox(height: 10),
                      TaskFilterBar(),
                      SizedBox(height: 12),
                      Expanded(child: TaskListSection()),
                    ],
                  ),
                ),
              ),
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _openCreateTaskSheet(pageContext),
                icon: const Icon(Icons.add),
                label: const Text('New Task'),
              ),
            );
          },
        ),
      ),
    );
  }
}

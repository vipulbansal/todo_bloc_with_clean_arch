import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../pages/task_detail_page.dart';

class TaskListSection extends StatelessWidget {
  const TaskListSection({super.key});

  String _formatDueDateTime(BuildContext context, DateTime dueDate) {
    final String date =
        '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
    final String time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(dueDate));
    return '$date, $time';
  }

  bool _isOverdue(Task task) {
    if (task.isCompleted || task.dueDate == null) {
      return false;
    }
    return !task.dueDate!.isAfter(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskBloc, TaskState>(
      listener: (BuildContext context, TaskState state) {
        if (state is TaskOperationFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (BuildContext context, TaskState state) {
        if (state is TaskLoading || state is TaskInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TaskLoaded) {
          if (state.tasks.isEmpty) {
            final bool hasSearchQuery = state.searchQuery.isNotEmpty;
            String emptyTitle = 'No task created yet';
            String emptySubtitle = 'Tap + New Task to create your first one.';
            if (hasSearchQuery) {
              emptyTitle = 'No matching tasks found';
              emptySubtitle = 'Try a different keyword.';
            } else if (state.activeFilter == TaskFilter.pending) {
              emptyTitle = 'No pending tasks';
              emptySubtitle = 'You are all caught up.';
            } else if (state.activeFilter == TaskFilter.completed) {
              emptyTitle = 'No completed tasks yet';
              emptySubtitle = 'Completed tasks will show here.';
            } else if (state.activeFilter == TaskFilter.dueToday) {
              emptyTitle = 'No tasks due today';
              emptySubtitle = 'Tasks due today will show here.';
            } else if (state.activeFilter == TaskFilter.overdue) {
              emptyTitle = 'No overdue tasks';
              emptySubtitle = 'Great job staying on track.';
            } else if (state.activeFilter == TaskFilter.archived) {
              emptyTitle = 'No archived tasks';
              emptySubtitle = 'Archived tasks will appear here.';
            }
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.task_alt_outlined, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    emptyTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(emptySubtitle),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: state.tasks.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final task = state.tasks[index];
              final bool isOverdue = _isOverdue(task);
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap:
                      () => context.pushNamed(
                        'task-detail',
                        extra: TaskDetailRouteData(
                          task: task,
                          onTaskUpdated: (updatedTask) {
                            context.read<TaskBloc>().add(
                              TaskUpdateRequested(task: updatedTask),
                            );
                          },
                          onTaskDeleted: (taskId) {
                            context.read<TaskBloc>().add(
                              TaskDeleteRequested(taskId: taskId),
                            );
                          },
                        ),
                      ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 10,
                          height: 48,
                          decoration: BoxDecoration(
                            color:
                                isOverdue
                                    ? Theme.of(context).colorScheme.error
                                    : Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                task.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  decoration:
                                      task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                ),
                              ),
                              if (isOverdue) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  'OVERDUE',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (task.category?.isNotEmpty == true)
                                    task.category!,
                                  task.isCompleted ? 'Completed' : 'Pending',
                                  'Priority: ${task.priority.name}',
                                  if (task.dueDate != null)
                                    'Due: ${_formatDueDateTime(context, task.dueDate!)}',
                                ].join(' • '),
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Checkbox(
                          value: task.isCompleted,
                          onChanged: (bool? value) {
                            if (value == null) {
                              return;
                            }
                            context.read<TaskBloc>().add(
                              TaskCompletionToggledRequested(
                                task: task,
                                isCompleted: value,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }

        if (state is TaskOperationFailure) {
          return Center(child: Text(state.message));
        }

        return const SizedBox.shrink();
      },
    );
  }
}

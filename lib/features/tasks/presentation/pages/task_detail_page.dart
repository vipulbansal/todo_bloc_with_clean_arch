import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../widgets/task_create_form.dart';

class TaskDetailRouteData {
  const TaskDetailRouteData({
    required this.task,
    required this.onTaskUpdated,
    required this.onTaskDeleted,
  });

  final Task task;
  final void Function(Task updatedTask) onTaskUpdated;
  final void Function(String taskId) onTaskDeleted;
}

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({
    required this.task,
    required this.onTaskUpdated,
    required this.onTaskDeleted,
    super.key,
  });

  final Task task;
  final void Function(Task updatedTask) onTaskUpdated;
  final void Function(String taskId) onTaskDeleted;

  Future<void> _openEditTaskSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return Scaffold(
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
                sheetTitle: 'Edit Task',
                submitLabel: 'Update Task',
                initialTitle: task.title,
                initialDescription: task.description,
                initialCategory: task.category,
                initialDueDateTime: task.dueDate,
                initialReminderDateTime: task.reminderDate,
                initialPriority: task.priority,
                onSubmit: (TaskFormInput input) {
                  onTaskUpdated(
                    Task(
                      id: task.id,
                      title: input.title,
                      description: input.description,
                      category: input.category,
                      dueDate: input.dueDate,
                      reminderDate: input.reminderDate,
                      isCompleted: task.isCompleted,
                      isArchived: task.isArchived,
                      priority: input.priority,
                      createdAt: task.createdAt,
                    ),
                  );
                },
                onCreated: () {
                  Navigator.of(sheetContext).pop();
                  context.pop();
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmAndDeleteTask(BuildContext context) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: const Text(
            'This action cannot be undone. Do you want to continue?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    onTaskDeleted(task.id);
    if (context.mounted) {
      context.pop();
    }
  }

  void _toggleCompletion(BuildContext context) {
    onTaskUpdated(task.copyWith(isCompleted: !task.isCompleted));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isOverdue =
        !task.isCompleted &&
        task.dueDate != null &&
        !task.dueDate!.isAfter(DateTime.now());
    final String dueDateLabel =
        task.dueDate == null
            ? 'No due date'
            : [
              '${task.dueDate!.year}-${task.dueDate!.month.toString().padLeft(2, '0')}-${task.dueDate!.day.toString().padLeft(2, '0')}',
              MaterialLocalizations.of(
                context,
              ).formatTimeOfDay(TimeOfDay.fromDateTime(task.dueDate!)),
            ].join(', ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _openEditTaskSheet(context),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit task',
          ),
          IconButton(
            onPressed: () => _toggleCompletion(context),
            icon: Icon(
              task.isCompleted
                  ? Icons.radio_button_unchecked
                  : Icons.check_circle_outline,
            ),
            tooltip: task.isCompleted ? 'Mark as pending' : 'Mark as completed',
          ),
          IconButton(
            onPressed: () => _confirmAndDeleteTask(context),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete task',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      task.description?.isNotEmpty == true
                          ? task.description!
                          : 'No description',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        Chip(
                          label: Text(
                            task.isCompleted
                                ? 'Status: Completed'
                                : 'Status: Pending',
                          ),
                        ),
                        if (isOverdue)
                          Chip(
                            backgroundColor:
                                Theme.of(context).colorScheme.errorContainer,
                            label: Text(
                              'Overdue',
                              style: TextStyle(
                                color:
                                    Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        Chip(label: Text('Priority: ${task.priority.name}')),
                        Chip(
                          label: Text(
                            task.category?.isNotEmpty == true
                                ? 'Category: ${task.category}'
                                : 'Category: None',
                          ),
                        ),
                        Chip(label: Text('Due: $dueDateLabel')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

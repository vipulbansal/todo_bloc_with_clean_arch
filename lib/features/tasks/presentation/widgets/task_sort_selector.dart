import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/task_bloc.dart';

class TaskSortSelector extends StatelessWidget {
  const TaskSortSelector({super.key});

  String _labelFor(TaskSort sort) {
    switch (sort) {
      case TaskSort.newestFirst:
        return 'Newest first';
      case TaskSort.oldestFirst:
        return 'Oldest first';
      case TaskSort.dueDate:
        return 'Due date';
      case TaskSort.priority:
        return 'Priority';
      case TaskSort.alphabetical:
        return 'Alphabetical';
      case TaskSort.manual:
        return 'Manual';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      buildWhen: (TaskState previous, TaskState current) {
        if (previous is TaskLoaded && current is TaskLoaded) {
          return previous.activeSort != current.activeSort;
        }
        return current is TaskLoaded;
      },
      builder: (BuildContext context, TaskState state) {
        final TaskSort activeSort = state is TaskLoaded
            ? state.activeSort
            : TaskSort.newestFirst;
        return PopupMenuButton<TaskSort>(
          tooltip: 'Sort tasks',
          onSelected: (TaskSort value) {
            context.read<TaskBloc>().add(TaskSortChanged(value));
          },
          itemBuilder: (BuildContext context) {
            return TaskSort.values
                .map(
                  (TaskSort option) => PopupMenuItem<TaskSort>(
                    value: option,
                    child: Text(_labelFor(option)),
                  ),
                )
                .toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.sort_rounded, size: 18),
                const SizedBox(width: 6),
                Text(
                  _labelFor(activeSort),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

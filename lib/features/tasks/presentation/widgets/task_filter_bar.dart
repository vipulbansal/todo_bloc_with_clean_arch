import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/task_bloc.dart';

class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({super.key});

  String _labelFor(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.pending:
        return 'Pending';
      case TaskFilter.completed:
        return 'Completed';
      case TaskFilter.dueToday:
        return 'Due Today';
      case TaskFilter.overdue:
        return 'Overdue';
      case TaskFilter.archived:
        return 'Archived';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      buildWhen: (TaskState previous, TaskState current) {
        if (previous is TaskLoaded && current is TaskLoaded) {
          return previous.activeFilter != current.activeFilter;
        }
        return current is TaskLoaded;
      },
      builder: (BuildContext context, TaskState state) {
        final TaskFilter activeFilter = state is TaskLoaded
            ? state.activeFilter
            : TaskFilter.all;
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: TaskFilter.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int index) {
              final TaskFilter filter = TaskFilter.values[index];
              return ChoiceChip(
                label: Text(_labelFor(filter)),
                selected: activeFilter == filter,
                onSelected: (_) {
                  context.read<TaskBloc>().add(TaskFilterChanged(filter));
                },
              );
            },
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';

class TaskFormInput {
  const TaskFormInput({
    required this.title,
    this.description,
    this.category,
    this.dueDate,
    this.reminderDate,
    required this.priority,
  });

  final String title;
  final String? description;
  final String? category;
  final DateTime? dueDate;
  final DateTime? reminderDate;
  final TaskPriority priority;
}

class TaskCreateForm extends StatefulWidget {
  const TaskCreateForm({
    required this.sheetTitle,
    required this.submitLabel,
    required this.onSubmit,
    this.onCreated,
    this.initialTitle,
    this.initialDescription,
    this.initialCategory,
    this.initialDueDateTime,
    this.initialReminderDateTime,
    this.initialPriority = TaskPriority.medium,
    super.key,
  });

  final String sheetTitle;
  final String submitLabel;
  final void Function(TaskFormInput input) onSubmit;
  final VoidCallback? onCreated;
  final String? initialTitle;
  final String? initialDescription;
  final String? initialCategory;
  final DateTime? initialDueDateTime;
  final DateTime? initialReminderDateTime;
  final TaskPriority initialPriority;

  @override
  State<TaskCreateForm> createState() => _TaskCreateFormState();
}

class _TaskCreateFormState extends State<TaskCreateForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;
  DateTime? _dueDateTime;
  DateTime? _reminderDateTime;
  late TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialDescription ?? '',
    );
    _categoryController = TextEditingController(text: widget.initialCategory ?? '');
    _dueDateTime = widget.initialDueDateTime;
    _reminderDateTime = widget.initialReminderDateTime;
    _priority = widget.initialPriority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _selectDueDateTime(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initial = _dueDateTime ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );

    if (!context.mounted || picked == null) {
      return;
    }

    final TimeOfDay initialTime = _dueDateTime == null
        ? TimeOfDay.fromDateTime(now)
        : TimeOfDay.fromDateTime(_dueDateTime!);
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (!context.mounted || pickedTime == null) {
      return;
    }

    setState(() {
      _dueDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  String _dueDateLabel(BuildContext context) {
    if (_dueDateTime == null) {
      return 'Pick Due Date & Time (optional)';
    }

    final DateTime dueDate = _dueDateTime!;
    final String date =
        '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
    final String time =
        MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(dueDate));
    return 'Due: $date, $time';
  }

  Future<void> _selectReminderDateTime(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initial = _reminderDateTime ?? _dueDateTime ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );

    if (!context.mounted || picked == null) {
      return;
    }

    final TimeOfDay initialTime = _reminderDateTime == null
        ? TimeOfDay.fromDateTime(now)
        : TimeOfDay.fromDateTime(_reminderDateTime!);
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (!context.mounted || pickedTime == null) {
      return;
    }

    setState(() {
      _reminderDateTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  String _reminderLabel(BuildContext context) {
    if (_reminderDateTime == null) {
      return 'Pick Reminder Date & Time (optional)';
    }

    final DateTime reminderDate = _reminderDateTime!;
    final String date =
        '${reminderDate.year}-${reminderDate.month.toString().padLeft(2, '0')}-${reminderDate.day.toString().padLeft(2, '0')}';
    final String time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(reminderDate));
    return 'Reminder: $date, $time';
  }

  void _showValidationSnackBar() {
    const SnackBar snackBar = SnackBar(
      content: Text('Task title cannot be empty.'),
      behavior: SnackBarBehavior.floating,
    );
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  void _showReminderValidationSnackBar() {
    const SnackBar snackBar = SnackBar(
      content: Text('Reminder time must be in the future.'),
      behavior: SnackBarBehavior.floating,
    );
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  String _priorityLabel(TaskPriority priority) {
    final String value = priority.name;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  InputDecoration _fieldDecoration({
    required BuildContext context,
    required String label,
    IconData? icon,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool hasDueDate = _dueDateTime != null;
    final bool hasReminderDate = _reminderDateTime != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.task_alt_rounded,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                widget.sheetTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context: context,
              label: 'Title',
              icon: Icons.title_rounded,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            textInputAction: TextInputAction.newline,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context: context,
              label: 'Description (optional)',
              icon: Icons.notes_rounded,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _categoryController,
            textInputAction: TextInputAction.done,
            decoration: _fieldDecoration(
              context: context,
              label: 'Category/Tag (optional)',
              icon: Icons.sell_outlined,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Priority',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<TaskPriority>(
            showSelectedIcon: false,
            style: ButtonStyle(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            segments: TaskPriority.values
                .map(
                  (TaskPriority item) => ButtonSegment<TaskPriority>(
                    value: item,
                    label: Text(_priorityLabel(item)),
                  ),
                )
                .toList(),
            selected: <TaskPriority>{_priority},
            onSelectionChanged: (Set<TaskPriority> value) {
              setState(() {
                _priority = value.first;
              });
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Due Date & Time',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectDueDateTime(context),
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(hasDueDate ? 'Change' : 'Pick'),
                      ),
                    ),
                    if (hasDueDate) ...<Widget>[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => setState(() => _dueDateTime = null),
                        tooltip: 'Clear due date',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
                if (hasDueDate)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _dueDateLabel(context),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Reminder',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectReminderDateTime(context),
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: Text(hasReminderDate ? 'Change' : 'Pick'),
                      ),
                    ),
                    if (hasReminderDate) ...<Widget>[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => setState(() => _reminderDateTime = null),
                        tooltip: 'Clear reminder',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
                if (hasReminderDate)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _reminderLabel(context),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              final String title = _titleController.text.trim();
              if (title.isEmpty) {
                _showValidationSnackBar();
                return;
              }
              if (_reminderDateTime != null &&
                  !_reminderDateTime!.isAfter(DateTime.now())) {
                _showReminderValidationSnackBar();
                return;
              }

              widget.onSubmit(
                TaskFormInput(
                  title: title,
                  description: _descriptionController.text,
                  category: _categoryController.text,
                  dueDate: _dueDateTime,
                  reminderDate: _reminderDateTime,
                  priority: _priority,
                ),
              );

              _titleController.clear();
              _descriptionController.clear();
              _categoryController.clear();
              setState(() {
                _dueDateTime = null;
                _reminderDateTime = null;
                _priority = TaskPriority.medium;
              });
              widget.onCreated?.call();
            },
            icon: const Icon(Icons.add),
            label: Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_filter_provider.dart';
import '../providers/task_provider.dart';
import 'create_task_screen.dart';
import 'task_details_screen.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskStreamProvider);
    final filtered = ref.watch(filteredTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(error.toString(), textAlign: TextAlign.center),
          ),
        ),
        data: (_) => Column(
          children: [
            const _FilterBar(),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyView(
                      icon: Icons.task_outlined,
                      title: 'No tasks found',
                      message: 'Try changing your filters or add a new task.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          _TaskCard(task: filtered[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priority = ref.watch(priorityFilterProvider);
    final status = ref.watch(statusFilterProvider);
    final sort = ref.watch(sortOrderProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterMenu<TaskPriorityFilter>(
                  label: priority == TaskPriorityFilter.all
                      ? 'Priority: All'
                      : 'Priority: ${priority.name}',
                  value: priority,
                  values: TaskPriorityFilter.values,
                  labelFor: (value) => value == TaskPriorityFilter.all
                      ? 'All'
                      : value.name[0].toUpperCase() + value.name.substring(1),
                  onChanged: (value) =>
                      ref.read(priorityFilterProvider.notifier).state = value,
                ),
                const SizedBox(width: 8),
                _FilterMenu<TaskStatusFilter>(
                  label: status == TaskStatusFilter.all
                      ? 'Status: All'
                      : 'Status: ${status.name}',
                  value: status,
                  values: TaskStatusFilter.values,
                  labelFor: (value) => value == TaskStatusFilter.all
                      ? 'All Tasks'
                      : value.name[0].toUpperCase() + value.name.substring(1),
                  onChanged: (value) =>
                      ref.read(statusFilterProvider.notifier).state = value,
                ),
                const SizedBox(width: 8),
                _FilterMenu<TaskSortOrder>(
                  label: sort == TaskSortOrder.earliest
                      ? 'Earliest first'
                      : 'Latest first',
                  value: sort,
                  values: TaskSortOrder.values,
                  labelFor: (value) => value == TaskSortOrder.earliest
                      ? 'Earliest first'
                      : 'Latest first',
                  onChanged: (value) =>
                      ref.read(sortOrderProvider.notifier).state = value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterMenu<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> values;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;
  const _FilterMenu({
    required this.label,
    required this.value,
    required this.values,
    required this.labelFor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => values
          .map(
            (item) => PopupMenuItem(value: item, child: Text(labelFor(item))),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(10),
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final TaskEntity task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final priorityColor = task.priority == TaskPriority.high
        ? AppColors.danger
        : task.priority == TaskPriority.medium
        ? AppColors.warning
        : AppColors.success;
    final overdue = !task.isCompleted && task.dueDate.isBefore(DateTime.now());

    return Card(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.isCompleted,
                onChanged: (_) async {
                  try {
                    await ref.read(toggleTaskStatusUseCaseProvider).call(task);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.toString())));
                    }
                  }
                },
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: overdue
                              ? AppColors.danger
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          AppDateUtils.full(task.dueDate),
                          style: TextStyle(
                            fontSize: 12,
                            color: overdue
                                ? AppColors.danger
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: priorityColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            task.priority.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: priorityColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TaskDetailsScreen(task: task),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

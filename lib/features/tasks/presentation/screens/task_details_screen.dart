import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/app_widgets.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/task_provider.dart';
import 'edit_task_screen.dart';

class TaskDetailsScreen extends ConsumerWidget {
  final TaskEntity task;
  const TaskDetailsScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestTask =
        ref
            .watch(taskStreamProvider)
            .valueOrNull
            ?.where((item) => item.id == task.id)
            .firstOrNull ??
        task;
    final priorityColor = latestTask.priority == TaskPriority.high
        ? AppColors.danger
        : latestTask.priority == TaskPriority.medium
        ? AppColors.warning
        : AppColors.success;

    Future<void> deleteTask() async {
      if (!await confirmDelete(context)) return;
      try {
        await ref
            .read(deleteTaskUseCaseProvider)
            .call(latestTask.userId, latestTask.id);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Task deleted')));
          Navigator.pop(context);
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            tooltip: 'Edit task',
            onPressed: () async {
              final updated = await Navigator.push<TaskEntity>(
                context,
                MaterialPageRoute(
                  builder: (_) => EditTaskScreen(task: latestTask),
                ),
              );
              if (updated != null && context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    latestTask.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    latestTask.priority.name.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: priorityColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      latestTask.description.isEmpty
                          ? 'No description provided.'
                          : latestTask.description,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Due date'),
                    subtitle: Text(AppDateUtils.full(latestTask.dueDate)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline_rounded),
                    title: const Text('Created'),
                    subtitle: Text(AppDateUtils.withTime(latestTask.createdAt)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.update_rounded),
                    title: const Text('Updated'),
                    subtitle: Text(AppDateUtils.withTime(latestTask.updatedAt)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              title: const Text('Task completed'),
              value: latestTask.isCompleted,
              onChanged: (_) async {
                try {
                  await ref
                      .read(toggleTaskStatusUseCaseProvider)
                      .call(latestTask);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.toString())));
                  }
                }
              },
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Edit Task',
              onPressed: () async {
                final updated = await Navigator.push<TaskEntity>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditTaskScreen(task: latestTask),
                  ),
                );
                if (updated != null && context.mounted) Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Delete Task',
              outlined: true,
              onPressed: deleteTask,
            ),
          ],
        ),
      ),
    );
  }
}

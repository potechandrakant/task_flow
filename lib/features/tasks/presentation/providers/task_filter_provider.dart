import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task_entity.dart';
import 'task_provider.dart';

enum TaskPriorityFilter { all, high, medium, low }

enum TaskStatusFilter { all, completed, incomplete }

enum TaskSortOrder { earliest, latest }

final priorityFilterProvider = StateProvider<TaskPriorityFilter>(
  (ref) => TaskPriorityFilter.all,
);
final statusFilterProvider = StateProvider<TaskStatusFilter>(
  (ref) => TaskStatusFilter.all,
);
final sortOrderProvider = StateProvider<TaskSortOrder>(
  (ref) => TaskSortOrder.earliest,
);

final filteredTasksProvider = Provider<List<TaskEntity>>((ref) {
  final tasks = [
    ...(ref.watch(taskStreamProvider).valueOrNull ?? const <TaskEntity>[]),
  ];
  final priority = ref.watch(priorityFilterProvider);
  final status = ref.watch(statusFilterProvider);
  final sortOrder = ref.watch(sortOrderProvider);

  final filtered = tasks.where((task) {
    final priorityMatches =
        priority == TaskPriorityFilter.all ||
        task.priority.name == priority.name;
    final statusMatches =
        status == TaskStatusFilter.all ||
        (status == TaskStatusFilter.completed
            ? task.isCompleted
            : !task.isCompleted);
    return priorityMatches && statusMatches;
  }).toList();

  filtered.sort((a, b) {
    final comparison = a.dueDate.compareTo(b.dueDate);
    return sortOrder == TaskSortOrder.earliest ? comparison : -comparison;
  });
  return filtered;
});

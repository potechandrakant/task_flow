import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/task_remote_datasource.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/toggle_task_status_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(TaskRemoteDataSource(FirebaseFirestore.instance));
});

final getTasksUseCaseProvider = Provider(
  (ref) => GetTasksUseCase(ref.watch(taskRepositoryProvider)),
);
final createTaskUseCaseProvider = Provider(
  (ref) => CreateTaskUseCase(ref.watch(taskRepositoryProvider)),
);
final updateTaskUseCaseProvider = Provider(
  (ref) => UpdateTaskUseCase(ref.watch(taskRepositoryProvider)),
);
final deleteTaskUseCaseProvider = Provider(
  (ref) => DeleteTaskUseCase(ref.watch(taskRepositoryProvider)),
);
final toggleTaskStatusUseCaseProvider = Provider(
  (ref) => ToggleTaskStatusUseCase(ref.watch(taskRepositoryProvider)),
);

final taskStreamProvider = StreamProvider<List<TaskEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(getTasksUseCaseProvider).call(user.uid);
});

class DashboardStats {
  final int total;
  final int completed;
  final int pending;
  final int overdue;
  const DashboardStats({
    required this.total,
    required this.completed,
    required this.pending,
    required this.overdue,
  });

  double get completionPercent => total == 0 ? 0 : completed / total;
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final tasks =
      ref.watch(taskStreamProvider).valueOrNull ?? const <TaskEntity>[];
  final now = DateTime.now();
  final completed = tasks.where((task) => task.isCompleted).length;
  final overdue = tasks
      .where((task) => !task.isCompleted && task.dueDate.isBefore(now))
      .length;
  return DashboardStats(
    total: tasks.length,
    completed: completed,
    pending: tasks.length - completed,
    overdue: overdue,
  );
});

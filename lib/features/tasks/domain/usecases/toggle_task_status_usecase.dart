import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class ToggleTaskStatusUseCase {
  final TaskRepository repository;
  const ToggleTaskStatusUseCase(this.repository);

  Future<void> call(TaskEntity task) {
    return repository.updateTask(
      task.copyWith(isCompleted: !task.isCompleted, updatedAt: DateTime.now()),
    );
  }
}

import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTaskUseCase {
  final TaskRepository repository;
  const UpdateTaskUseCase(this.repository);

  Future<void> call(TaskEntity task) => repository.updateTask(task);
}

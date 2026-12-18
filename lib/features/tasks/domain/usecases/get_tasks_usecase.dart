import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository repository;
  const GetTasksUseCase(this.repository);

  Stream<List<TaskEntity>> call(String userId) => repository.watchTasks(userId);
}

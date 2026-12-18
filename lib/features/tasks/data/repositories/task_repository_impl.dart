import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource dataSource;
  TaskRepositoryImpl(this.dataSource);

  @override
  Stream<List<TaskEntity>> watchTasks(String userId) {
    return dataSource.watchTasks(userId).handleError((Object error) {
      throw Failure(_firestoreMessage(error));
    });
  }

  @override
  Future<void> createTask(TaskEntity task) =>
      _runWrite(() => dataSource.createTask(task));

  @override
  Future<void> updateTask(TaskEntity task) =>
      _runWrite(() => dataSource.updateTask(task));

  @override
  Future<void> deleteTask(String userId, String taskId) {
    return _runWrite(() => dataSource.deleteTask(userId, taskId));
  }

  Future<void> _runWrite(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseException catch (error) {
      throw Failure(_firestoreMessage(error));
    }
  }

  String _firestoreMessage(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'You do not have permission to access this data.';
      }
      if (error.code == 'unavailable') {
        return 'The service is unavailable. Check your connection.';
      }
    }
    return 'Could not complete this task operation. Please try again.';
  }
}

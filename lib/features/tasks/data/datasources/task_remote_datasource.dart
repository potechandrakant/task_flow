import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';

class TaskRemoteDataSource {
  final FirebaseFirestore firestore;
  TaskRemoteDataSource(this.firestore);

  CollectionReference<Map<String, dynamic>> _tasks(String userId) {
    return firestore.collection('users').doc(userId).collection('tasks');
  }

  Stream<List<TaskEntity>> watchTasks(String userId) {
    return _tasks(userId).snapshots().map((snapshot) {
      final tasks = snapshot.docs.map(TaskModel.fromFirestore).toList();
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return tasks;
    });
  }

  Future<void> createTask(TaskEntity task) async {
    await _tasks(task.userId)
        .doc(task.id)
        .set(TaskModel.fromEntity(task).toMap(useServerTimestamp: true));
  }

  Future<void> updateTask(TaskEntity task) async {
    await _tasks(task.userId)
        .doc(task.id)
        .update(TaskModel.fromEntity(task).toMap(useServerTimestamp: false));
  }

  Future<void> deleteTask(String userId, String taskId) {
    return _tasks(userId).doc(taskId).delete();
  }
}

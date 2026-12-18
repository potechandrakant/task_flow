import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gig_workers_app/features/tasks/data/models/task_model.dart';
import 'package:gig_workers_app/features/tasks/domain/entities/task_entity.dart';

void main() {
  test('TaskModel serializes and deserializes Firestore values', () {
    final now = DateTime(2026, 12, 17, 10);
    final task = TaskModel(
      id: 'task-1',
      userId: 'user-1',
      title: 'Deliver package',
      description: 'Route 42',
      dueDate: now,
      priority: TaskPriority.high,
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
    );

    final map = task.toMap();
    final restored = TaskModel.fromMap(map, documentId: 'task-1');

    expect(restored.id, 'task-1');
    expect(restored.priority, TaskPriority.high);
    expect(restored.dueDate, now);
  });

  test('TaskModel rejects unknown priority by defaulting to medium', () {
    final now = Timestamp.fromDate(DateTime.now());
    final task = TaskModel.fromMap({
      'id': 'task-1',
      'userId': 'user-1',
      'title': 'Task',
      'description': '',
      'dueDate': now,
      'priority': 'urgent',
      'isCompleted': false,
      'createdAt': now,
      'updatedAt': now,
    });
    expect(task.priority, TaskPriority.medium);
  });
}

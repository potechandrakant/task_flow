import 'package:flutter_test/flutter_test.dart';
import 'package:gig_workers_app/features/tasks/domain/entities/task_entity.dart';

void main() {
  TaskEntity task({
    required String id,
    required TaskPriority priority,
    required bool completed,
    required DateTime dueDate,
  }) {
    return TaskEntity(
      id: id,
      userId: 'user-1',
      title: id,
      description: '',
      dueDate: dueDate,
      priority: priority,
      isCompleted: completed,
      createdAt: dueDate,
      updatedAt: dueDate,
    );
  }

  test('filters tasks by priority and completion status', () {
    final now = DateTime(2026, 12, 17);
    final tasks = [
      task(
        id: 'a',
        priority: TaskPriority.high,
        completed: false,
        dueDate: now,
      ),
      task(
        id: 'b',
        priority: TaskPriority.medium,
        completed: true,
        dueDate: now.add(const Duration(days: 1)),
      ),
      task(
        id: 'c',
        priority: TaskPriority.high,
        completed: true,
        dueDate: now.add(const Duration(days: 2)),
      ),
    ];

    final filtered = tasks
        .where(
          (item) => item.priority == TaskPriority.high && !item.isCompleted,
        )
        .toList();

    expect(filtered.map((item) => item.id), ['a']);
  });

  test('sorts tasks by earliest due date', () {
    final now = DateTime(2026, 12, 17);
    final tasks = [
      task(
        id: 'late',
        priority: TaskPriority.low,
        completed: false,
        dueDate: now.add(const Duration(days: 4)),
      ),
      task(
        id: 'early',
        priority: TaskPriority.low,
        completed: false,
        dueDate: now,
      ),
    ];

    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));

    expect(tasks.first.id, 'early');
  });

  test('dashboard counts completed and overdue tasks', () {
    final now = DateTime(2026, 12, 17);
    final tasks = [
      task(
        id: 'done',
        priority: TaskPriority.low,
        completed: true,
        dueDate: now.subtract(const Duration(days: 1)),
      ),
      task(
        id: 'overdue',
        priority: TaskPriority.high,
        completed: false,
        dueDate: now.subtract(const Duration(days: 2)),
      ),
      task(
        id: 'pending',
        priority: TaskPriority.medium,
        completed: false,
        dueDate: now.add(const Duration(days: 2)),
      ),
    ];

    final completed = tasks.where((item) => item.isCompleted).length;
    final overdue = tasks
        .where((item) => !item.isCompleted && item.dueDate.isBefore(now))
        .length;

    expect(completed, 1);
    expect(overdue, 1);
  });
}

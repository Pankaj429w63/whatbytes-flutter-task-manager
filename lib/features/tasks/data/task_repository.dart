import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants.dart';
import '../domain/task_model.dart';

/// Handles Firestore CRUD operations under `users/{uid}/tasks/{taskId}`.
class TaskRepository {
  TaskRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(AppConstants.tasksCollection);
  }

  /// Streams all tasks for [uid], always sorted by `dueDate` ascending.
  Stream<List<TaskModel>> watchTasks(String uid) {
    return _tasksRef(uid)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TaskModel.fromFirestore).toList());
  }

  Future<void> addTask({
    required String uid,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) async {
    final now = DateTime.now();
    await _tasksRef(uid).add({
      'title': title.trim(),
      'description': description.trim(),
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority.firestoreValue,
      'completed': false,
      'createdAt': Timestamp.fromDate(now),
    });
  }

  Future<void> updateTask({
    required String uid,
    required TaskModel task,
  }) async {
    await _tasksRef(uid).doc(task.id).update({
      'title': task.title.trim(),
      'description': task.description.trim(),
      'dueDate': Timestamp.fromDate(task.dueDate),
      'priority': task.priority.firestoreValue,
      'completed': task.completed,
    });
  }

  Future<void> toggleCompleted({
    required String uid,
    required String taskId,
    required bool completed,
  }) async {
    await _tasksRef(uid).doc(taskId).update({'completed': completed});
  }

  Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {
    await _tasksRef(uid).doc(taskId).delete();
  }
}

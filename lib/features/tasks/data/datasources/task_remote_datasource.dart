import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks(String userId);
  Stream<List<TaskModel>> getTasksStream(String userId);
  Future<TaskModel> addTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String taskId, String userId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final FirebaseFirestore _firestore;

  TaskRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference get _tasksCollection =>
      _firestore.collection('tasks');

  @override
  Future<List<TaskModel>> getTasks(String userId) async {
    try {
      final snapshot = await _tasksCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch tasks: ${e.toString()}');
    }
  }

  @override
  Stream<List<TaskModel>> getTasksStream(String userId) {
    return _tasksCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList());
  }

  @override
  Future<TaskModel> addTask(TaskModel task) async {
    try {
      final docRef = await _tasksCollection.add(task.toMap());
      final doc = await docRef.get();
      return TaskModel.fromFirestore(doc);
    } catch (e) {
      throw ServerException('Failed to add task: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      await _tasksCollection.doc(task.id).update(task.toMap());
      final doc = await _tasksCollection.doc(task.id).get();
      return TaskModel.fromFirestore(doc);
    } catch (e) {
      throw ServerException('Failed to update task: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTask(String taskId, String userId) async {
    try {
      await _tasksCollection.doc(taskId).delete();
    } catch (e) {
      throw ServerException('Failed to delete task: ${e.toString()}');
    }
  }
}

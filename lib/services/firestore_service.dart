import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore, FirebaseAuth? firebaseAuth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      _firestore.collection('tasks');

  User? get _currentUser => _firebaseAuth.currentUser;

  String get _currentUserId {
    final user = _currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'You must be logged in to manage tasks.',
      );
    }
    return user.uid;
  }

  Stream<List<TaskModel>> getUserTasks() {
    final user = _currentUser;
    if (user == null) {
      return Stream.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unauthenticated',
          message: 'Please login again to view your tasks.',
        ),
      );
    }

    return _tasksCollection
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromDocument(doc)).toList(),
        );
  }

  Future<void> addTask({required String title, required String description}) {
    final task = TaskModel(
      id: '',
      title: title.trim(),
      description: description.trim(),
      createdAt: Timestamp.now(),
      userId: _currentUserId,
    );
    return _tasksCollection.add(task.toMap());
  }

  Future<void> updateTask({
    required String taskId,
    required String title,
    required String description,
  }) async {
    final uid = _currentUserId;
    final taskRef = _tasksCollection.doc(taskId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(taskRef);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'This task no longer exists.',
        );
      }

      if (data['userId'] != uid) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'You can only edit your own tasks.',
        );
      }

      transaction.update(taskRef, {
        'title': title.trim(),
        'description': description.trim(),
      });
    });
  }

  Future<void> deleteTask(String taskId) async {
    final uid = _currentUserId;
    final taskRef = _tasksCollection.doc(taskId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(taskRef);
      final data = snapshot.data();

      if (!snapshot.exists || data == null) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'not-found',
          message: 'This task no longer exists.',
        );
      }

      if (data['userId'] != uid) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'You can only delete your own tasks.',
        );
      }

      transaction.delete(taskRef);
    });
  }

  static String friendlyFirestoreError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'unavailable':
          return 'No internet connection. Please try again.';
        case 'permission-denied':
          return 'You do not have permission to access this task.';
        case 'unauthenticated':
          return 'Please login again to continue.';
        case 'not-found':
          return 'This task no longer exists.';
        case 'failed-precondition':
          return 'Firestore needs an index for userId and createdAt. Create the suggested composite index in Firebase Console.';
        default:
          return error.message ?? 'Database error. Please try again.';
      }
    }
    return 'Could not complete the request. Please try again.';
  }
}

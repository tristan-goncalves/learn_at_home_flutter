import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Task>> getUserTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
          final tasks = snap.docs.map((doc) => Task.fromFirestore(doc)).toList();
          tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return tasks;
        });
  }

  Future<void> addTask(Task task) async {
    await _firestore.collection('tasks').add(task.toMap());
  }

  Future<void> updateTask(String id, Task task) async {
    await _firestore.collection('tasks').doc(id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _firestore.collection('tasks').doc(id).delete();
  }

  Future<void> toggleComplete(String id, bool completed) async {
    await _firestore.collection('tasks').doc(id).update({'completed': completed});
  }
}

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<CalendarEvent>> getUserEvents(String userId) {
    return _firestore
        .collection('events')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snap) {
          final events = snap.docs.map((doc) => CalendarEvent.fromFirestore(doc)).toList();
          events.sort((a, b) => a.date.compareTo(b.date));
          return events;
        });
  }

  Future<void> addEvent(CalendarEvent event) async {
    await _firestore.collection('events').add(event.toMap());
  }

  Future<void> updateEvent(String id, CalendarEvent event) async {
    await _firestore.collection('events').doc(id).update(event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    await _firestore.collection('events').doc(id).delete();
  }
}

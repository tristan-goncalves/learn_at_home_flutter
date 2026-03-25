import 'package:cloud_firestore/cloud_firestore.dart';

class Task {
  final String? id;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool completed;
  final String userId;
  final DateTime createdAt;
  final String? createdBy;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.completed,
    required this.userId,
    required this.createdAt,
    this.createdBy,
  });

  factory Task.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completed: data['completed'] ?? false,
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'],
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'dueDate': Timestamp.fromDate(dueDate),
        'completed': completed,
        'userId': userId,
        'createdAt': Timestamp.fromDate(createdAt),
        if (createdBy != null) 'createdBy': createdBy,
      };

  Task copyWith({bool? completed}) => Task(
        id: id,
        title: title,
        description: description,
        dueDate: dueDate,
        completed: completed ?? this.completed,
        userId: userId,
        createdAt: createdAt,
        createdBy: createdBy,
      );
}

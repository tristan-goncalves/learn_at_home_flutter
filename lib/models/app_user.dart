import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String? photoURL;
  final String role; // 'student' | 'tutor'
  final DateTime createdAt;
  final String? tutorId;
  final List<String>? studentIds;
  final List<String>? contactIds;

  AppUser({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.photoURL,
    required this.role,
    required this.createdAt,
    this.tutorId,
    this.studentIds,
    this.contactIds,
  });

  String get displayName => '$firstName $lastName';

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      photoURL: data['photoURL'],
      role: data['role'] ?? 'student',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tutorId: data['tutorId'],
      studentIds: (data['studentIds'] as List?)?.map((e) => e.toString()).toList(),
      contactIds: (data['contactIds'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'photoURL': photoURL,
        'role': role,
        'createdAt': Timestamp.fromDate(createdAt),
        if (tutorId != null) 'tutorId': tutorId,
        if (studentIds != null) 'studentIds': studentIds,
        if (contactIds != null) 'contactIds': contactIds,
      };
}

import 'package:cloud_firestore/cloud_firestore.dart';

class ContactRequest {
  final String? id;
  final String fromUid;
  final String fromDisplayName;
  final String toEmail;
  final String status; // 'pending' | 'accepted' | 'rejected'
  final DateTime createdAt;

  ContactRequest({
    this.id,
    required this.fromUid,
    required this.fromDisplayName,
    required this.toEmail,
    required this.status,
    required this.createdAt,
  });

  factory ContactRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactRequest(
      id: doc.id,
      fromUid: data['fromUid'] ?? '',
      fromDisplayName: data['fromDisplayName'] ?? '',
      toEmail: data['toEmail'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

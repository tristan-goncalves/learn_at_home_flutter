import 'package:cloud_firestore/cloud_firestore.dart';
import 'participant_info.dart';

class Conversation {
  final String? id;
  final List<String> participants;
  final List<ParticipantInfo>? participantDetails;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int? unreadCount;
  final DateTime createdAt;

  Conversation({
    this.id,
    required this.participants,
    this.participantDetails,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount,
    required this.createdAt,
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Conversation(
      id: doc.id,
      participants: (data['participants'] as List?)?.map((e) => e.toString()).toList() ?? [],
      participantDetails: (data['participantDetails'] as List?)
          ?.map((p) => ParticipantInfo.fromMap(p as Map<String, dynamic>))
          .toList(),
      lastMessage: data['lastMessage'],
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate(),
      unreadCount: data['unreadCount'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'participants': participants,
        'participantDetails': participantDetails?.map((p) => p.toMap()).toList(),
        'lastMessage': lastMessage,
        'lastMessageTime': lastMessageTime != null ? Timestamp.fromDate(lastMessageTime!) : null,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

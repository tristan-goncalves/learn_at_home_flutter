import 'package:cloud_firestore/cloud_firestore.dart';
import 'participant_info.dart';

class CalendarEvent {
  final String? id;
  final String title;
  final String description;
  final DateTime date;
  final String creatorId;
  final List<String> participants;
  final List<ParticipantInfo>? participantPhotos;
  final DateTime createdAt;

  CalendarEvent({
    this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.creatorId,
    required this.participants,
    this.participantPhotos,
    required this.createdAt,
  });

  factory CalendarEvent.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CalendarEvent(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      creatorId: data['creatorId'] ?? '',
      participants: (data['participants'] as List?)?.map((e) => e.toString()).toList() ?? [],
      participantPhotos: (data['participantPhotos'] as List?)
          ?.map((p) => ParticipantInfo.fromMap(p as Map<String, dynamic>))
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'date': Timestamp.fromDate(date),
        'creatorId': creatorId,
        'participants': participants,
        'participantPhotos': participantPhotos?.map((p) => p.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

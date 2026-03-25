import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Conversation>> getUserConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snap) {
          final convs = snap.docs.map((doc) => Conversation.fromFirestore(doc)).toList();
          convs.sort((a, b) {
            final aTime = a.lastMessageTime ?? a.createdAt;
            final bTime = b.lastMessageTime ?? b.createdAt;
            return bTime.compareTo(aTime);
          });
          return convs;
        });
  }

  Stream<List<Message>> getMessages(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map((doc) => Message.fromFirestore(doc)).toList());
  }

  Future<String> createConversation(
      List<String> participants, List<ParticipantInfo> details) async {
    final doc = await _firestore.collection('conversations').add({
      'participants': participants,
      'participantDetails': details.map((d) => d.toMap()).toList(),
      'lastMessage': '',
      'lastMessageTime': Timestamp.now(),
      'createdAt': Timestamp.now(),
    });
    return doc.id;
  }

  Future<Conversation?> findConversationBetween(String uid1, String uid2) async {
    final snap = await _firestore
        .collection('conversations')
        .where('participants', arrayContains: uid1)
        .get();
    for (final doc in snap.docs) {
      final conv = Conversation.fromFirestore(doc);
      if (conv.participants.contains(uid2) && conv.participants.length == 2) {
        return conv;
      }
    }
    return null;
  }

  Future<void> sendMessage(
      String conversationId, String senderId, String content) async {
    final msg = Message(
      senderId: senderId,
      content: content,
      timestamp: DateTime.now(),
      read: false,
    );
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add(msg.toMap());

    await _firestore.collection('conversations').doc(conversationId).update({
      'lastMessage': content,
      'lastMessageTime': Timestamp.now(),
    });
  }

  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    final snap = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('read', isEqualTo: false)
        .get();

    for (final doc in snap.docs) {
      if ((doc.data()['senderId'] ?? '') != userId) {
        await doc.reference.update({'read': true});
      }
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    await _firestore.collection('conversations').doc(conversationId).delete();
  }

  Stream<int> watchUnreadCount(String userId) {
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .snapshots()
        .asyncMap((convSnap) async {
          int count = 0;
          for (final conv in convSnap.docs) {
            final msgs = await _firestore
                .collection('conversations')
                .doc(conv.id)
                .collection('messages')
                .where('read', isEqualTo: false)
                .get();
            count += msgs.docs
                .where((d) => (d.data()['senderId'] ?? '') != userId)
                .length;
          }
          return count;
        });
  }
}

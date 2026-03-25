import 'package:cloud_firestore/cloud_firestore.dart';
import '../env.dart';
import 'email_service.dart';

class ContactRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendContactRequest(
      String fromUid, String fromDisplayName, String toEmail) async {
    final doc = await _firestore.collection('contactRequests').add({
      'fromUid': fromUid,
      'fromDisplayName': fromDisplayName,
      'toEmail': toEmail,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });

    final validationLink = '${Env.appBaseUrl}/#/valider-contact?token=${doc.id}';

    await EmailService.sendContactInvitation(
      toEmail: toEmail,
      fromName: fromDisplayName,
      validationLink: validationLink,
    );
  }

  Future<void> acceptRequest(String requestId, String acceptorUid) async {
    final doc = await _firestore.collection('contactRequests').doc(requestId).get();
    if (!doc.exists) throw Exception('REQUEST_INVALID');

    final data = doc.data() as Map<String, dynamic>;
    if (data['status'] != 'pending') throw Exception('REQUEST_INVALID');

    final fromUid = data['fromUid'] as String;

    await _firestore.collection('contactRequests').doc(requestId).update({
      'status': 'accepted',
    });

    // Add each other as contacts
    await _firestore.collection('users').doc(fromUid).update({
      'contactIds': FieldValue.arrayUnion([acceptorUid]),
    });
    await _firestore.collection('users').doc(acceptorUid).update({
      'contactIds': FieldValue.arrayUnion([fromUid]),
    });
  }

  Future<void> removeContact(String userId, String contactId) async {
    await _firestore.collection('users').doc(userId).update({
      'contactIds': FieldValue.arrayRemove([contactId]),
    });
    await _firestore.collection('users').doc(contactId).update({
      'contactIds': FieldValue.arrayRemove([userId]),
    });
  }
}

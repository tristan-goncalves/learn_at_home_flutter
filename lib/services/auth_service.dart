import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _auth.currentUser != null;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser != null) {
      final user = await getUserData(firebaseUser.uid);
      if (user != null) {
        _currentUser = user;
      } else {
        // Fallback
        final nameParts = (firebaseUser.displayName ?? '').split(' ');
        _currentUser = AppUser(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          firstName: nameParts.isNotEmpty ? nameParts[0] : '',
          lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          role: 'student',
          createdAt: DateTime.now(),
        );
        try {
          await _firestore.collection('users').doc(firebaseUser.uid).set(
                _currentUser!.toMap(),
                SetOptions(merge: true),
              );
        } catch (_) {}
      }
    } else {
      _currentUser = null;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    String? tutorEmail,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName('$firstName $lastName');

    await _firestore.collection('users').doc(cred.user!.uid).set({
      'uid': cred.user!.uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'photoURL': null,
      'createdAt': Timestamp.now(),
    });

    if (role == 'student' && tutorEmail != null) {
      final tutor = await findUserByEmail(tutorEmail);
      if (tutor == null || tutor.role != 'tutor') {
        throw Exception('TUTOR_NOT_FOUND');
      }
      await _firestore.collection('users').doc(tutor.uid).update({
        'studentIds': FieldValue.arrayUnion([cred.user!.uid]),
      });
      await _firestore.collection('users').doc(cred.user!.uid).set(
        {'tutorId': tutor.uid},
        SetOptions(merge: true),
      );
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<AppUser?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) return AppUser.fromFirestore(doc);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<AppUser?> findUserByEmail(String email) async {
    try {
      final snap = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      if (snap.docs.isNotEmpty) return AppUser.fromFirestore(snap.docs.first);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshCurrentUser() async {
    if (_currentUser == null) return;
    final fresh = await getUserData(_currentUser!.uid);
    if (fresh != null) {
      _currentUser = fresh;
      notifyListeners();
    }
  }

  Future<void> updateUserProfile(String uid,
      {String? firstName, String? lastName, String? photoURL}) async {
    final updateData = <String, dynamic>{};
    if (firstName != null) updateData['firstName'] = firstName;
    if (lastName != null) updateData['lastName'] = lastName;
    if (photoURL != null) updateData['photoURL'] = photoURL;

    await _firestore.collection('users').doc(uid).set(updateData, SetOptions(merge: true));
    await refreshCurrentUser();
  }
}

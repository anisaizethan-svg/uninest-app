import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class FirestoreUserService {
  FirestoreUserService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore? get _instance {
    if (_firestore != null) {
      return _firestore;
    }

    try {
      return FirebaseFirestore.instance;
    } on FirebaseException {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> get _usersCollection {
    final firestore = _instance;
    if (firestore == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'no-app',
        message: 'Firebase is not initialized.',
      );
    }
    return firestore.collection('users');
  }

  Future<void> createUserDocument({
    required String uid,
    required String email,
    required String name,
    String university = '',
  }) {
    return _usersCollection.doc(uid).set({
      'uid': uid,
      'email': email,
      'name': name,
      'bio': '',
      'university': university,
      'preferredLocation': '',
      'budgetMin': 0,
      'budgetMax': 0,
      'roommatePreference': '',
      'isVerified': false,
      'isProfileCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    final document = await _usersCollection.doc(uid).get();
    final data = document.data();
    if (!document.exists || data == null) {
      return null;
    }

    return UserModel.fromMap(data);
  }

  Future<void> completeProfile({
    required String uid,
    required String email,
    required String name,
    required String bio,
    required String university,
    required String preferredLocation,
    required int budgetMin,
    required int budgetMax,
    required String roommatePreference,
    bool isVerified = false,
  }) async {
    final document = await _usersCollection.doc(uid).get();
    final payload = <String, dynamic>{
      'uid': uid,
      'email': email,
      'name': name,
      'bio': bio,
      'university': university,
      'preferredLocation': preferredLocation,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'roommatePreference': roommatePreference,
      'isVerified': isVerified,
      'isProfileCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!document.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await _usersCollection.doc(uid).set(payload, SetOptions(merge: true));
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/auth_user_profile.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<AuthUserProfile?> getProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AuthUserProfile.fromDoc(uid: uid, doc: doc);
  }
}



import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/skin_profile.dart';

class SkinProfileService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's UID
  String _getUserId() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not logged in.');
    }

    return user.uid;
  }

  // Save skin profile to Firestore
  Future<void> saveProfile(SkinProfile profile) async {
    final uid = _getUserId();

    await _firestore.collection('users').doc(uid).set(
      profile.toMap(),
      SetOptions(merge: true),
    );
  }

  // Load skin profile from Firestore
  Future<SkinProfile?> loadProfile() async {
    final uid = _getUserId();

    final document = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final data = document.data();

    if (data == null || !data.containsKey('skinType')) {
      return null;
    }

    return SkinProfile.fromMap(data);
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserProfile?> signUp({
    required String name,
    required int age,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;

    await user.updateDisplayName(name);

    final profile = UserProfile(
      uid: user.uid,
      name: name,
      age: age,
      email: email,
    );

    await _firestore.collection('users').doc(user.uid).set(profile.toMap());
    return profile;
  }

  Future<UserProfile?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;

    return fetchUserProfile(user.uid);
  }

  Future<UserProfile?> fetchUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      final user = _auth.currentUser;
      return UserProfile(
        uid: uid,
        name: user?.displayName ?? 'User',
        age: 0,
        email: user?.email ?? '',
      );
    }
    return UserProfile.fromMap(uid, doc.data()!);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
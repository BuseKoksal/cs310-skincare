import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/diary_entry.dart';

class DiaryService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get userId {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('No user is signed in');
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _diaryRef {
    return _db.collection('users').doc(userId).collection('diary');
  }

  Future<List<DiaryEntry>> getEntries() async {
    final snapshot = await _diaryRef.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => DiaryEntry.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> addEntry(DiaryEntry entry) async {
    await _diaryRef.add(entry.toMap());
  }

  Future<void> updateEntry(DiaryEntry entry) async {
    await _diaryRef.doc(entry.id).update(entry.toMap());
  }

  Future<void> deleteEntry(String id) async {
    await _diaryRef.doc(id).delete();
  }
}

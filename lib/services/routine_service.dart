
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';

class RoutineService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user UID
  String _getUserId() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not logged in.');
    }

    return user.uid;
  }

  // Get user's routine collection
  CollectionReference<Map<String, dynamic>>
  _routineCollection() {
    final uid = _getUserId();

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('routine');
  }

  // Add product to morning or evening routine
  Future<bool> addProduct(
      Product product,
      bool isMorning,
      ) async {
    final routineType =
    isMorning ? 'morning' : 'evening';

    final documentId =
        '${routineType}_${product.id}';

    final document =
    _routineCollection().doc(documentId);

    return _firestore.runTransaction<bool>(
          (transaction) async {
        final snapshot =
        await transaction.get(document);

        // Prevent duplicate products
        if (snapshot.exists) {
          return false;
        }

        transaction.set(document, {
          ...product.toMap(),
          'routineType': routineType,
          'addedAt': FieldValue.serverTimestamp(),
        });

        return true;
      },
    );
  }

  // Load products from selected routine
  Future<List<Product>> loadProducts(
      bool isMorning,
      ) async {
    final routineType =
    isMorning ? 'morning' : 'evening';

    final snapshot = await _routineCollection()
        .where(
      'routineType',
      isEqualTo: routineType,
    )
        .get();

    return snapshot.docs.map((document) {
      return Product.fromMap(document.data());
    }).toList();
  }

  // Remove product from selected routine
  Future<void> removeProduct(
      Product product,
      bool isMorning,
      ) async {
    final routineType =
    isMorning ? 'morning' : 'evening';

    final documentId =
        '${routineType}_${product.id}';

    await _routineCollection()
        .doc(documentId)
        .delete();
  }
}

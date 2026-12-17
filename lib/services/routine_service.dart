
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'product_service.dart';
import '../models/product.dart';

class RoutineService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ProductService _productService = ProductService();


  String _getUserId() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not logged in.');
    }

    return user.uid;
  }


  CollectionReference<Map<String, dynamic>>
  _routineCollection() {
    final uid = _getUserId();

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('routine');
  }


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

    final catalog = await _productService.loadProducts();

    final productsById = {
      for (final product in catalog) product.id: product,
    };

    return snapshot.docs.map((document) {
      final savedProduct = Product.fromMap(document.data());

      return productsById[savedProduct.id] ?? savedProduct;
    }).toList();
  }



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

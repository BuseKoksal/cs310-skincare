
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product.dart';
import '../services/routine_service.dart';

class RoutineProvider extends ChangeNotifier {
  final RoutineService _service = RoutineService();

  String? _uid;
  int _sessionVersion = 0;

  List<Product> _morningProducts = [];
  List<Product> _eveningProducts = [];

  bool _isLoading = false;
  bool _isUpdating = false;
  String? _error;

  List<Product> get morningProducts =>
      List.unmodifiable(_morningProducts);

  List<Product> get eveningProducts =>
      List.unmodifiable(_eveningProducts);

  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  String? get error => _error;


  void updateUser(String? uid) {
    if (_uid == uid) return;

    _uid = uid;
    _sessionVersion++;

    _morningProducts = [];
    _eveningProducts = [];

    _isLoading = false;
    _isUpdating = false;
    _error = null;

    notifyListeners();
  }

  bool _isCurrentSession(int version) {
    return version == _sessionVersion &&
        _uid != null &&
        FirebaseAuth.instance.currentUser?.uid == _uid;
  }

  // LOAD MORNING AND EVENING ROUTINES
  Future<void> loadRoutines() async {
    final version = _sessionVersion;

    if (!_isCurrentSession(version)) return;
    if (_isLoading || _isUpdating) return;

    _isLoading = true;
    _error = null;

    _morningProducts = [];
    _eveningProducts = [];

    notifyListeners();

    try {
      final results = await Future.wait([
        _service.loadProducts(true),
        _service.loadProducts(false),
      ]);

      if (!_isCurrentSession(version)) return;

      _morningProducts = results[0];
      _eveningProducts = results[1];
    } catch (e) {
      if (!_isCurrentSession(version)) return;

      _error = 'Failed to load routines.';
      debugPrint('Routine loading error: $e');
    } finally {
      if (_isCurrentSession(version)) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }


  Future<bool> addProduct(
      Product product,
      bool isMorning,
      ) async {
    final version = _sessionVersion;

    if (!_isCurrentSession(version)) return false;
    if (_isUpdating || _isLoading) return false;

    _isUpdating = true;
    _error = null;

    notifyListeners();

    try {
      final added = await _service.addProduct(
        product,
        isMorning,
      );

      if (!_isCurrentSession(version)) return false;

      if (!added) {
        _error = 'This product is already in your routine.';
        return false;
      }

      final products = isMorning
          ? _morningProducts
          : _eveningProducts;

      if (!products.any((item) => item.id == product.id)) {
        products.add(product);
      }

      return true;
    } catch (e) {
      if (!_isCurrentSession(version)) return false;

      _error = 'Failed to add product.';
      debugPrint('Routine adding error: $e');

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isUpdating = false;
        notifyListeners();
      }
    }
  }


  Future<bool> removeProduct(
      Product product,
      bool isMorning,
      ) async {
    final version = _sessionVersion;

    if (!_isCurrentSession(version)) return false;
    if (_isUpdating || _isLoading) return false;

    _isUpdating = true;
    _error = null;

    notifyListeners();

    try {
      await _service.removeProduct(
        product,
        isMorning,
      );

      if (!_isCurrentSession(version)) return false;

      final products = isMorning
          ? _morningProducts
          : _eveningProducts;

      products.removeWhere(
            (item) => item.id == product.id,
      );

      return true;
    } catch (e) {
      if (!_isCurrentSession(version)) return false;

      _error = 'Failed to remove product.';
      debugPrint('Routine removing error: $e');

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isUpdating = false;
        notifyListeners();
      }
    }
  }
}

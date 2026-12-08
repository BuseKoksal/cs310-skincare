
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/routine_service.dart';

class RoutineProvider extends ChangeNotifier {
  final RoutineService _service = RoutineService();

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

  // Load morning and evening routines
  Future<void> loadRoutines() async {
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

      _morningProducts = results[0];
      _eveningProducts = results[1];
    } catch (e) {
      _error = 'Failed to load routines.';
      debugPrint('Routine loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add product to routine
  Future<bool> addProduct(
      Product product,
      bool isMorning,
      ) async {
    if (_isUpdating || _isLoading) return false;

    _isUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final added = await _service.addProduct(
        product,
        isMorning,
      );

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
      _error = 'Failed to add product.';
      debugPrint('Routine adding error: $e');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Remove product from routine
  Future<bool> removeProduct(
      Product product,
      bool isMorning,
      ) async {
    if (_isUpdating || _isLoading) return false;

    _isUpdating = true;
    _error = null;
    notifyListeners();

    try {
      await _service.removeProduct(
        product,
        isMorning,
      );

      final products = isMorning
          ? _morningProducts
          : _eveningProducts;

      products.removeWhere(
            (item) => item.id == product.id,
      );

      return true;
    } catch (e) {
      _error = 'Failed to remove product.';
      debugPrint('Routine removing error: $e');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }
}

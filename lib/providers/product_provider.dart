
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  static const String _categoryKey = 'selected_category';

  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  final List<String> categories = const [
    'All',
    'Cleanser',
    'Serum',
    'Moisturizer',
    'Sunscreen',
  ];

  // Load products and saved category
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loadSavedCategory();
      _products = await _productService.loadProducts();
    } catch (e) {
      _error = 'Failed to load products.';
      debugPrint('Product loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Restore category from SharedPreferences
  Future<void> _loadSavedCategory() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedCategory = prefs.getString(_categoryKey);

      if (savedCategory != null &&
          categories.contains(savedCategory)) {
        _selectedCategory = savedCategory;
      }
    } catch (e) {
      debugPrint('Category loading error: $e');
    }
  }

  // Update search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Update and save selected category
  Future<void> setCategory(String category) async {
    if (!categories.contains(category)) return;

    _selectedCategory = category;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(_categoryKey, category);
    } catch (e) {
      debugPrint('Category saving error: $e');
    }
  }

  // Filter products
  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'All' ||
              product.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }
}

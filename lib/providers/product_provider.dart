
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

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

  // Load products from JSON
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _productService.loadProducts();
    } catch (e) {
      _error = 'Failed to load products.';
      debugPrint('Product loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Update selected category
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Filter products by search and category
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

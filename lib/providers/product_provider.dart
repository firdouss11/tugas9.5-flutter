import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  // Products state
  List<Product> _products = [];
  List<Product> _trendingProducts = [];
  List<Product> _featuredProducts = [];
  List<ProductCategory> _categories = [];

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get products => _products;
  List<Product> get trendingProducts => _trendingProducts;
  List<Product> get featuredProducts => _featuredProducts;
  List<ProductCategory> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all products
  Future<void> loadProducts({
    String? category,
    String? search,
    bool showLoading = true,
  }) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final response = await _productService.getProducts(
        category: category,
        search: search,
      );

      if (response.success && response.data != null) {
        _products = response.data!;
        _error = null;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Failed to load products: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load trending products
  Future<void> loadTrendingProducts({bool showLoading = false}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final response = await _productService.getTrendingProducts();

      if (response.success && response.data != null) {
        _trendingProducts = response.data!;
        _error = null;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Failed to load trending products: $e';
    } finally {
      if (showLoading) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  /// Load featured products
  Future<void> loadFeaturedProducts({bool showLoading = false}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final response = await _productService.getFeaturedProducts();

      if (response.success && response.data != null) {
        _featuredProducts = response.data!;
        _error = null;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Failed to load featured products: $e';
    } finally {
      if (showLoading) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  /// Load categories
  Future<void> loadCategories({bool showLoading = false}) async {
    if (showLoading) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final response = await _productService.getCategories();

      if (response.success && response.data != null) {
        _categories = response.data!;
        _error = null;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Failed to load categories: $e';
    } finally {
      if (showLoading) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  /// Refresh all data (for pull-to-refresh)
  Future<void> refreshAll() async {
    final futures = [
      loadProducts(showLoading: false),
      loadTrendingProducts(showLoading: false),
      loadFeaturedProducts(showLoading: false),
      loadCategories(showLoading: false),
    ];

    await Future.wait(futures);
  }

  /// Search products
  Future<void> searchProducts(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productService.searchProducts(query);

      if (response.success && response.data != null) {
        _products = response.data!;
        _error = null;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = 'Search failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Get product by slug (from cache or API)
  Product? getProductBySlug(String slug) {
    // First, try to find in current products list
    try {
      return _products.firstWhere((p) => p.slug == slug);
    } catch (e) {
      // Not found in current list
      return null;
    }
  }

  /// Filter products by category
  List<Product> getProductsByCategory(String categorySlug) {
    return _products.where((p) => p.category?.slug == categorySlug).toList();
  }
  /// Add a new product
  Future<bool> addProduct(Map<String, dynamic> productData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productService.createProduct(productData);

      if (response.success && response.data != null) {
        _products.insert(0, response.data!);
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to add product: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update an existing product
  Future<bool> updateProduct(int id, Map<String, dynamic> productData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productService.updateProduct(id, productData);

      if (response.success && response.data != null) {
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = response.data!;
        }
        
        // Also update trending/featured if they exist there
        final trendingIndex = _trendingProducts.indexWhere((p) => p.id == id);
        if (trendingIndex != -1) {
          _trendingProducts[trendingIndex] = response.data!;
        }
        
        final featuredIndex = _featuredProducts.indexWhere((p) => p.id == id);
        if (featuredIndex != -1) {
          _featuredProducts[featuredIndex] = response.data!;
        }

        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to update product: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a product
  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productService.deleteProduct(id);

      if (response.success) {
        _products.removeWhere((p) => p.id == id);
        _trendingProducts.removeWhere((p) => p.id == id);
        _featuredProducts.removeWhere((p) => p.id == id);
        
        _error = null;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to delete product: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

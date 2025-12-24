import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/api_response.dart';

class ProductService {
  // Update this with your Laravel API URL
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  /// Get all products
  Future<ApiResponse<List<Product>>> getProducts({
    String? category,
    String? search,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final Map<String, String> queryParams = {};
      
      if (category != null) queryParams['category'] = category;
      if (search != null) queryParams['search'] = search;
      if (sortBy != null) queryParams['sort_by'] = sortBy;
      if (sortOrder != null) queryParams['sort_order'] = sortOrder;

      final uri = Uri.parse('$baseUrl/products').replace(
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> productsJson = jsonData['data'] as List;
          final products = productsJson
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();

          return ApiResponse<List<Product>>(
            success: true,
            message: jsonData['message'] as String? ?? 'Products retrieved successfully',
            data: products,
          );
        } else {
          return ApiResponse<List<Product>>(
            success: false,
            message: jsonData['message'] as String? ?? 'Failed to load products',
          );
        }
      } else {
        return ApiResponse<List<Product>>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Product>>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Get trending products
  Future<ApiResponse<List<Product>>> getTrendingProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products/trending'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> productsJson = jsonData['data'] as List;
          final products = productsJson
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();

          return ApiResponse<List<Product>>(
            success: true,
            message: jsonData['message'] as String? ?? 'Trending products retrieved',
            data: products,
          );
        } else {
          return ApiResponse<List<Product>>(
            success: false,
            message: jsonData['message'] as String? ?? 'Failed to load trending products',
          );
        }
      } else {
        return ApiResponse<List<Product>>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Product>>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Get featured products
  Future<ApiResponse<List<Product>>> getFeaturedProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products/featured'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> productsJson = jsonData['data'] as List;
          final products = productsJson
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();

          return ApiResponse<List<Product>>(
            success: true,
            message: jsonData['message'] as String? ?? 'Featured products retrieved',
            data: products,
          );
        } else {
          return ApiResponse<List<Product>>(
            success: false,
            message: jsonData['message'] as String? ?? 'Failed to load featured products',
          );
        }
      } else {
        return ApiResponse<List<Product>>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Product>>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Get single product by slug
  Future<ApiResponse<Product>> getProduct(String slug) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products/$slug'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final product = Product.fromJson(jsonData['data'] as Map<String, dynamic>);

          return ApiResponse<Product>(
            success: true,
            message: jsonData['message'] as String? ?? 'Product retrieved',
            data: product,
          );
        } else {
          return ApiResponse<Product>(
            success: false,
            message: jsonData['message'] as String? ?? 'Product not found',
          );
        }
      } else if (response.statusCode == 404) {
        return ApiResponse<Product>(
          success: false,
          message: 'Product not found',
        );
      } else {
        return ApiResponse<Product>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<Product>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Search products
  Future<ApiResponse<List<Product>>> searchProducts(String query) async {
    try {
      final uri = Uri.parse('$baseUrl/products/search').replace(
        queryParameters: {'q': query},
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> productsJson = jsonData['data'] as List;
          final products = productsJson
              .map((json) => Product.fromJson(json as Map<String, dynamic>))
              .toList();

          return ApiResponse<List<Product>>(
            success: true,
            message: jsonData['message'] as String? ?? 'Search completed',
            data: products,
          );
        } else {
          return ApiResponse<List<Product>>(
            success: false,
            message: jsonData['message'] as String? ?? 'Search failed',
          );
        }
      } else {
        return ApiResponse<List<Product>>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Product>>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Get all categories
  Future<ApiResponse<List<ProductCategory>>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true && jsonData['data'] != null) {
          final List<dynamic> categoriesJson = jsonData['data'] as List;
          final categories = categoriesJson
              .map((json) => ProductCategory.fromJson(json as Map<String, dynamic>))
              .toList();

          return ApiResponse<List<ProductCategory>>(
            success: true,
            message: jsonData['message'] as String? ?? 'Categories retrieved',
            data: categories,
          );
        } else {
          return ApiResponse<List<ProductCategory>>(
            success: false,
            message: jsonData['message'] as String? ?? 'Failed to load categories',
          );
        }
      } else {
        return ApiResponse<List<ProductCategory>>(
          success: false,
          message: 'Server error: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<ProductCategory>>(
        success: false,
        message: 'Error: $e',
      );
    }
  }
  /// Create a new product
  Future<ApiResponse<Product>> createProduct(Map<String, dynamic> productData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(productData),
      );

      final Map<String, dynamic> jsonData = json.decode(response.body);
      
      if (response.statusCode == 201) {
        return ApiResponse<Product>(
          success: true,
          message: jsonData['message'] as String? ?? 'Product created',
          data: Product.fromJson(jsonData['data'] as Map<String, dynamic>),
        );
      } else {
        return ApiResponse<Product>(
          success: false,
          message: jsonData['message'] as String? ?? 'Failed to create product',
        );
      }
    } catch (e) {
      return ApiResponse<Product>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Update an existing product
  Future<ApiResponse<Product>> updateProduct(int id, Map<String, dynamic> productData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/products/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(productData),
      );

      final Map<String, dynamic> jsonData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse<Product>(
          success: true,
          message: jsonData['message'] as String? ?? 'Product updated',
          data: Product.fromJson(jsonData['data'] as Map<String, dynamic>),
        );
      } else {
        return ApiResponse<Product>(
          success: false,
          message: jsonData['message'] as String? ?? 'Failed to update product',
        );
      }
    } catch (e) {
      return ApiResponse<Product>(
        success: false,
        message: 'Error: $e',
      );
    }
  }

  /// Delete a product
  Future<ApiResponse<void>> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/products/$id'));

      final Map<String, dynamic> jsonData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: jsonData['message'] as String? ?? 'Product deleted',
        );
      } else {
        return ApiResponse<void>(
          success: false,
          message: jsonData['message'] as String? ?? 'Failed to delete product',
        );
      }
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        message: 'Error: $e',
      );
    }
  }
}

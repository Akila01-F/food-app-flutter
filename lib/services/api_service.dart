import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/menu_item.dart';

class ApiService {
  // Updated to use production URL
  static const String baseUrl = 'https://food-beverages-production.up.railway.app/api/v1';

  static const Map<String, String> headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  // Helper method to get image URL for production
  static String getImageUrl(String imagePath) {
    return 'https://food-beverages-production.up.railway.app/storage/$imagePath';
  }

  // Test API connection
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      print('API connection test failed: $e');
      return false;
    }
  }

  // Get all products from Laravel API
  static Future<List<MenuItem>> getProducts({
    int page = 1,
    int perPage = 50,
    String? categoryId,
    bool? featured,
    String? search,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final params = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (categoryId != null) params['category_id'] = categoryId;
      if (featured != null) params['featured'] = featured.toString();
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (sortBy != null) params['sort_by'] = sortBy;
      if (sortOrder != null) params['sort_order'] = sortOrder;

      final uri = Uri.parse('$baseUrl/products').replace(queryParameters: params);

      print('Fetching products from: $uri'); // Debug log

      final response = await http.get(uri, headers: headers);

      print('API Response Status: ${response.statusCode}'); // Debug log
      print('API Response Body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success' && data['data'] != null) {
          final List<dynamic> productsJson = data['data'];
          return productsJson.map((json) => MenuItem.fromApiJson(json)).toList();
        } else {
          throw ApiException(data['message'] ?? 'Failed to load products');
        }
      } else {
        throw ApiException('HTTP ${response.statusCode}: Failed to load products');
      }
    } catch (e) {
      print('Error fetching products: $e');
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Network error: $e');
    }
  }

  // Get categories from API
  static Future<List<Category>> getCategories({bool withProductsCount = false}) async {
    try {
      final params = <String, String>{};
      if (withProductsCount) params['with_products_count'] = 'true';

      final uri = Uri.parse('$baseUrl/categories').replace(queryParameters: params);
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final List<dynamic> categoriesJson = data['data'];
          return categoriesJson.map((json) => Category.fromJson(json)).toList();
        } else {
          throw ApiException(data['message'] ?? 'Failed to load categories');
        }
      } else {
        throw ApiException('HTTP ${response.statusCode}: Failed to load categories');
      }
    } catch (e) {
      print('Error fetching categories: $e');
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Network error: $e');
    }
  }

  // Get single product by ID
  static Future<MenuItem?> getProduct(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          return MenuItem.fromApiJson(data['data']);
        }
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw ApiException('HTTP ${response.statusCode}: Failed to load product');
      }
    } catch (e) {
      print('Error fetching product: $e');
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Network error: $e');
    }
    return null;
  }

  // Get featured products
  static Future<List<MenuItem>> getFeaturedProducts({int limit = 10}) async {
    try {
      final params = <String, String>{
        'featured': 'true',
        'per_page': limit.toString(),
      };

      final uri = Uri.parse('$baseUrl/products/featured').replace(queryParameters: params);
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final List<dynamic> productsJson = data['data'];
          return productsJson.map((json) => MenuItem.fromApiJson(json)).toList();
        } else {
          throw ApiException(data['message'] ?? 'Failed to load featured products');
        }
      } else {
        throw ApiException('HTTP ${response.statusCode}: Failed to load featured products');
      }
    } catch (e) {
      print('Error fetching featured products: $e');
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Network error: $e');
    }
  }

  // Search products
  static Future<List<MenuItem>> searchProducts(String query, {int limit = 20}) async {
    return getProducts(search: query, perPage: limit);
  }

  // Get products by category
  static Future<List<MenuItem>> getProductsByCategory(String categoryId, {int limit = 50}) async {
    return getProducts(categoryId: categoryId, perPage: limit);
  }
}

// Custom exception class for API errors
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}

// Category model for API responses
class Category {
  final String id;
  final String name;
  final String? description;
  final String? image;
  final int? productsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    this.description,
    this.image,
    this.productsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'].toString(),
      name: json['name'],
      description: json['description'],
      image: json['image'],
      productsCount: json['products_count'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'products_count': productsCount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() => name;
}

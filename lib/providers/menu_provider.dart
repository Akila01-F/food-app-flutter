import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/menu_item.dart';
import '../services/api_service.dart';

class MenuProvider with ChangeNotifier {
  List<MenuItem> _allMenuItems = [];
  List<MenuItem> _filteredMenuItems = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  bool _isLoadingApi = false;
  String? _error;
  String _currentCategory = 'All';
  String _searchQuery = '';
  bool _apiConnected = false;

  // Getters
  List<MenuItem> get menuItems => _filteredMenuItems;
  List<MenuItem> get allMenuItems => _allMenuItems;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isLoadingApi => _isLoadingApi;
  String? get error => _error;
  String get currentCategory => _currentCategory;
  String get selectedCategory => _currentCategory;
  String get searchQuery => _searchQuery;
  bool get apiConnected => _apiConnected;

  // Get unique categories from menu items
  List<String> get uniqueCategories {
    final categories = _allMenuItems.map((item) => item.category).toSet().toList();
    categories.sort();
    return ['All', ...categories];
  }

  // Get featured items (from both local and API)
  List<MenuItem> get featuredItems {
    return _allMenuItems.where((item) {
      // For API items, check isFeatured flag
      if (item.source == 'api') {
        return item.isFeatured == true;
      }
      // For local items, you can implement your own logic
      // For now, let's return items with rating > 4.5
      return item.rating > 4.5;
    }).take(10).toList();
  }

  MenuProvider() {
    _initializeData();
  }

  Future<void> _initializeData() async {
    _setLoading(true);
    _error = null;

    try {
      // Test API connection first
      _apiConnected = await ApiService.testConnection();

      // Load local data first (always available)
      await _loadLocalMenuItems();

      // If API is connected, load API data
      if (_apiConnected) {
        await _loadApiData();
      }

      _applyFilters();
    } catch (e) {
      _error = 'Failed to load menu data: $e';
      print('MenuProvider initialization error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadLocalMenuItems() async {
    try {
      final String response = await rootBundle.loadString('assets/data/menu_items.json');
      final List<dynamic> data = json.decode(response);

      final List<MenuItem> localItems = data.map((json) => MenuItem.fromLocalJson(json)).toList();

      // Add local items to the beginning of the list
      _allMenuItems.addAll(localItems);

      print('Loaded ${localItems.length} local menu items');
    } catch (e) {
      print('Error loading local menu items: $e');
      // Don't throw here as we want to continue with API data
    }
  }

  Future<void> _loadApiData() async {
    _setLoadingApi(true);

    try {
      // Load categories from API
      _categories = await ApiService.getCategories(withProductsCount: true);

      // Load products from API
      final List<MenuItem> apiProducts = await ApiService.getProducts(perPage: 100);

      // Add API products to the list
      _allMenuItems.addAll(apiProducts);

      print('Loaded ${apiProducts.length} products from API');
      print('Loaded ${_categories.length} categories from API');
    } catch (e) {
      print('Error loading API data: $e');
      // Don't throw here as local data should still work
    } finally {
      _setLoadingApi(false);
    }
  }

  // Public method to load menu items (required by screens)
  Future<void> loadMenuItems() async {
    await _initializeData();
  }

  // Filter by category
  void filterByCategory(String category) {
    _currentCategory = category;
    _applyFilters();
    notifyListeners();
  }

  // Get item by ID
  MenuItem? getItemById(String id) {
    try {
      return _allMenuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  // Retry API connection
  Future<void> retryApiConnection() async {
    if (_isLoadingApi) return;

    _setLoadingApi(true);
    _error = null;

    try {
      _apiConnected = await ApiService.testConnection();

      if (_apiConnected) {
        // Remove existing API items
        _allMenuItems.removeWhere((item) => item.source == 'api');

        // Reload API data
        await _loadApiData();
        _applyFilters();
      } else {
        _error = 'Could not connect to API server';
      }
    } catch (e) {
      _error = 'Failed to connect to API: $e';
    } finally {
      _setLoadingApi(false);
    }
  }

  // Refresh all data
  Future<void> refreshData() async {
    await _initializeData();
  }

  // Search products
  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  // Apply filters to show relevant items
  void _applyFilters() {
    _filteredMenuItems = _allMenuItems.where((item) {
      bool matchesCategory = _currentCategory == 'All' || item.category == _currentCategory;
      bool matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setLoadingApi(bool loading) {
    _isLoadingApi = loading;
    notifyListeners();
  }

  // Get items by category
  List<MenuItem> getItemsByCategory(String category) {
    if (category == 'All') {
      return _allMenuItems;
    }
    return _allMenuItems.where((item) => item.category == category).toList();
  }

  // Get local items only
  List<MenuItem> get localItems {
    return _allMenuItems.where((item) => item.source == 'local').toList();
  }

  // Get API items only
  List<MenuItem> get apiItems {
    return _allMenuItems.where((item) => item.source == 'api').toList();
  }

  // Data statistics for API status widget
  Map<String, int> get dataStats {
    final localCount = localItems.length;
    final apiCount = apiItems.length;
    final totalCount = _allMenuItems.length;

    return {
      'local': localCount,
      'api': apiCount,
      'total': totalCount,
    };
  }
}

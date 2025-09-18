import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/menu_item.dart';

class MenuProvider with ChangeNotifier {
  List<MenuItem> _menuItems = [];
  List<MenuItem> _filteredItems = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;

  List<MenuItem> get menuItems => _filteredItems;
  List<MenuItem> get allMenuItems => _menuItems;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;

  List<String> get categories => [
    'All',
    'Burgers',
    'Pizza',
    'Chinese',
    'Snacks',
    'Rice and Curry',
    'Beverages'
  ];

  Future<void> loadMenuItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String jsonString = await rootBundle.loadString('assets/data/menu_items.json');
      final List<dynamic> jsonData = json.decode(jsonString);

      _menuItems = jsonData.map((item) => MenuItem.fromJson(item)).toList();
      _filteredItems = List.from(_menuItems);

    } catch (e) {
      print('Error loading menu items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void searchItems(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredItems = _menuItems.where((item) {
      final matchesCategory = _selectedCategory == 'All' || item.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();

    notifyListeners();
  }

  MenuItem? getItemById(String id) {
    try {
      return _menuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  List<MenuItem> getItemsByCategory(String category) {
    return _menuItems.where((item) => item.category == category).toList();
  }
}

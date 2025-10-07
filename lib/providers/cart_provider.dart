import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => List.unmodifiable(_cartItems);

  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => _cartItems.isEmpty;

  void addToCart(MenuItem menuItem, {int quantity = 1}) {
    final existingIndex = _cartItems.indexWhere(
      (item) => item.menuItemId == menuItem.id,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += quantity;
    } else {
      _cartItems.add(
        CartItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          menuItemId: menuItem.id,
          name: menuItem.name,
          price: menuItem.price,
          image: menuItem.image ?? '', // Fix nullable image issue
          quantity: quantity,
          category: menuItem.category,
        ),
      );
    }
    notifyListeners();
  }

  // Add alias method for addItem to match usage in screens
  void addItem(MenuItem menuItem, {int quantity = 1}) {
    addToCart(menuItem, quantity: quantity);
  }

  void removeFromCart(String cartItemId) {
    _cartItems.removeWhere((item) => item.id == cartItemId);
    notifyListeners();
  }

  void updateQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(cartItemId);
      return;
    }

    final index = _cartItems.indexWhere((item) => item.id == cartItemId);
    if (index >= 0) {
      _cartItems[index].quantity = newQuantity;
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  CartItem? getCartItem(String menuItemId) {
    try {
      return _cartItems.firstWhere((item) => item.menuItemId == menuItemId);
    } catch (e) {
      return null;
    }
  }

  int getItemQuantity(String menuItemId) {
    final item = getCartItem(menuItemId);
    return item?.quantity ?? 0;
  }
}

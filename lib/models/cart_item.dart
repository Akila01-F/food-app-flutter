class CartItem {
  final String id;
  final String menuItemId;
  final String name;
  final double price;
  final String image;
  int quantity;
  final String category;

  CartItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.image,
    required this.quantity,
    required this.category,
  });

  double get totalPrice => price * quantity;

  CartItem copyWith({
    String? id,
    String? menuItemId,
    String? name,
    double? price,
    String? image,
    int? quantity,
    String? category,
  }) {
    return CartItem(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
    );
  }
}

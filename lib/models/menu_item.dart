import 'package:json_annotation/json_annotation.dart';

part 'menu_item.g.dart';

@JsonSerializable()
class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String? image;
  final bool isVegetarian;
  final List<String> ingredients;
  final NutritionInfo? nutritionInfo;
  final double rating;
  final String? preparationTime;

  // Laravel API specific fields
  final String? slug;
  @JsonKey(name: 'discounted_price')
  final double? discountedPrice;
  @JsonKey(name: 'final_price')
  final String? finalPrice;
  @JsonKey(name: 'has_discount')
  final bool? hasDiscount;
  @JsonKey(name: 'discount_percentage')
  final int? discountPercentage;
  @JsonKey(name: 'stock_quantity')
  final int? stockQuantity;
  @JsonKey(name: 'in_stock')
  final bool? inStock;
  final String? sku;
  final List<String>? images;
  @JsonKey(name: 'is_active')
  final bool? isActive;
  @JsonKey(name: 'is_featured')
  final bool? isFeatured;
  @JsonKey(name: 'spice_level')
  final String? spiceLevel;
  @JsonKey(name: 'preparation_time')
  final int? preparationTimeMinutes;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  // Source indicator
  final String source; // 'local' or 'api'

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.image,
    this.isVegetarian = false,
    this.ingredients = const [],
    this.nutritionInfo,
    this.rating = 0.0,
    this.preparationTime,
    this.slug,
    this.discountedPrice,
    this.finalPrice,
    this.hasDiscount,
    this.discountPercentage,
    this.stockQuantity,
    this.inStock,
    this.sku,
    this.images,
    this.isActive,
    this.isFeatured,
    this.spiceLevel,
    this.preparationTimeMinutes,
    this.createdAt,
    this.updatedAt,
    this.source = 'local',
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    // Check if this is from Laravel API or local JSON
    bool isFromAPI = json.containsKey('slug') || json.containsKey('final_price');

    if (isFromAPI) {
      return MenuItem.fromApiJson(json);
    } else {
      return MenuItem.fromLocalJson(json);
    }
  }

  // Factory for Laravel API data
  factory MenuItem.fromApiJson(Map<String, dynamic> json) {
    // Extract category name from nested category object
    String categoryName = '';
    if (json['category'] != null && json['category'] is Map) {
      categoryName = json['category']['name'] ?? '';
    } else if (json['category'] is String) {
      categoryName = json['category'];
    }

    // Get the primary image URL
    String? imageUrl;
    if (json['images'] != null && (json['images'] as List).isNotEmpty) {
      String imagePath = (json['images'] as List).first;
      imageUrl = 'http://127.0.0.1:8000/storage/$imagePath';
    }

    // Convert price string to double
    double price = 0.0;
    if (json['price'] is String) {
      price = double.tryParse(json['price']) ?? 0.0;
    } else if (json['price'] is num) {
      price = json['price'].toDouble();
    }

    return MenuItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: price,
      category: categoryName,
      image: imageUrl,
      isVegetarian: json['spice_level'] == null, // Assume no spice = vegetarian
      ingredients: json['ingredients'] != null
          ? [json['ingredients'].toString()]
          : [],
      rating: 4.0, // Default rating for API products
      preparationTime: json['preparation_time']?.toString(),
      slug: json['slug'],
      discountedPrice: json['discounted_price'] != null
          ? double.tryParse(json['discounted_price'].toString())
          : null,
      finalPrice: json['final_price'],
      hasDiscount: json['has_discount'],
      discountPercentage: json['discount_percentage'],
      stockQuantity: json['stock_quantity'],
      inStock: json['in_stock'] ?? true,
      sku: json['sku'],
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : null,
      isActive: json['is_active'],
      isFeatured: json['is_featured'],
      spiceLevel: json['spice_level'],
      preparationTimeMinutes: json['preparation_time'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      source: 'api',
    );
  }

  // Factory for local JSON data
  factory MenuItem.fromLocalJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      image: json['image'],
      isVegetarian: json['isVegetarian'] ?? false,
      ingredients: json['ingredients'] != null
          ? List<String>.from(json['ingredients'])
          : [],
      nutritionInfo: json['nutritionInfo'] != null
          ? NutritionInfo.fromJson(json['nutritionInfo'])
          : null,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      preparationTime: json['preparationTime'],
      source: 'local',
    );
  }

  Map<String, dynamic> toJson() => _$MenuItemToJson(this);

  // Get the effective price (discounted if available)
  double get effectivePrice {
    if (hasDiscount == true && discountedPrice != null) {
      return discountedPrice!;
    }
    return price;
  }

  // Check if item is available
  bool get isAvailable {
    return (inStock ?? true) && (isActive ?? true);
  }
}

@JsonSerializable()
class NutritionInfo {
  final int calories;
  final String protein;
  final String carbs;
  final String fat;

  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json) =>
      _$NutritionInfoFromJson(json);

  Map<String, dynamic> toJson() => _$NutritionInfoToJson(this);
}

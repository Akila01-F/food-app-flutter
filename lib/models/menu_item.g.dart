// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuItem _$MenuItemFromJson(Map<String, dynamic> json) => MenuItem(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  price: (json['price'] as num).toDouble(),
  category: json['category'] as String,
  image: json['image'] as String?,
  isVegetarian: json['isVegetarian'] as bool? ?? false,
  ingredients:
      (json['ingredients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  nutritionInfo: json['nutritionInfo'] == null
      ? null
      : NutritionInfo.fromJson(json['nutritionInfo'] as Map<String, dynamic>),
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  preparationTime: json['preparationTime'] as String?,
  slug: json['slug'] as String?,
  discountedPrice: (json['discounted_price'] as num?)?.toDouble(),
  finalPrice: json['final_price'] as String?,
  hasDiscount: json['has_discount'] as bool?,
  discountPercentage: (json['discount_percentage'] as num?)?.toInt(),
  stockQuantity: (json['stock_quantity'] as num?)?.toInt(),
  inStock: json['in_stock'] as bool?,
  sku: json['sku'] as String?,
  images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
  isActive: json['is_active'] as bool?,
  isFeatured: json['is_featured'] as bool?,
  spiceLevel: json['spice_level'] as String?,
  preparationTimeMinutes: (json['preparation_time'] as num?)?.toInt(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
  source: json['source'] as String? ?? 'local',
);

Map<String, dynamic> _$MenuItemToJson(MenuItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'price': instance.price,
  'category': instance.category,
  'image': instance.image,
  'isVegetarian': instance.isVegetarian,
  'ingredients': instance.ingredients,
  'nutritionInfo': instance.nutritionInfo,
  'rating': instance.rating,
  'preparationTime': instance.preparationTime,
  'slug': instance.slug,
  'discounted_price': instance.discountedPrice,
  'final_price': instance.finalPrice,
  'has_discount': instance.hasDiscount,
  'discount_percentage': instance.discountPercentage,
  'stock_quantity': instance.stockQuantity,
  'in_stock': instance.inStock,
  'sku': instance.sku,
  'images': instance.images,
  'is_active': instance.isActive,
  'is_featured': instance.isFeatured,
  'spice_level': instance.spiceLevel,
  'preparation_time': instance.preparationTimeMinutes,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
  'source': instance.source,
};

NutritionInfo _$NutritionInfoFromJson(Map<String, dynamic> json) =>
    NutritionInfo(
      calories: (json['calories'] as num).toInt(),
      protein: json['protein'] as String,
      carbs: json['carbs'] as String,
      fat: json['fat'] as String,
    );

Map<String, dynamic> _$NutritionInfoToJson(NutritionInfo instance) =>
    <String, dynamic>{
      'calories': instance.calories,
      'protein': instance.protein,
      'carbs': instance.carbs,
      'fat': instance.fat,
    };

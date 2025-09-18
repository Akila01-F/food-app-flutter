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
  image: json['image'] as String,
  isVegetarian: json['isVegetarian'] as bool,
  ingredients: (json['ingredients'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  nutritionInfo: NutritionInfo.fromJson(
    json['nutritionInfo'] as Map<String, dynamic>,
  ),
  rating: (json['rating'] as num).toDouble(),
  preparationTime: json['preparationTime'] as String,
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

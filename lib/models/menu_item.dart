import 'package:json_annotation/json_annotation.dart';

part 'menu_item.g.dart';

@JsonSerializable()
class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String image;
  final bool isVegetarian;
  final List<String> ingredients;
  final NutritionInfo nutritionInfo;
  final double rating;
  final String preparationTime;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.isVegetarian,
    required this.ingredients,
    required this.nutritionInfo,
    required this.rating,
    required this.preparationTime,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => _$MenuItemFromJson(json);
  Map<String, dynamic> toJson() => _$MenuItemToJson(this);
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

  factory NutritionInfo.fromJson(Map<String, dynamic> json) => _$NutritionInfoFromJson(json);
  Map<String, dynamic> toJson() => _$NutritionInfoToJson(this);
}

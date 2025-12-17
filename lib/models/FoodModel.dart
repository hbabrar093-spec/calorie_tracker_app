class FoodModel {
  int? id;
  String name;
  double calories;
  double protein;
  double fat;
  double carbs;
  String category;
  String unit;
  double servingSize;

  FoodModel({
    this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.category,
    required this.unit,
    required this.servingSize,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'fat': fat,
      'carbs': carbs,
      'category': category,
      'unit': unit,
      'serving_size': servingSize,
    };
  }

  factory FoodModel.fromMap(Map<String, dynamic> map) {
    return FoodModel(
      id: map['id'],
      name: map['name'],
      calories: map['calories'],
      protein: map['protein'],
      fat: map['fat'],
      carbs: map['carbs'],
      category: map['category'],
      unit: map['unit'],
      servingSize: map['serving_size'],
    );
  }
}

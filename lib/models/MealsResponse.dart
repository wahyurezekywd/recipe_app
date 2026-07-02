class MealsResponse {
  MealsResponse({
      this.meals,});

  MealsResponse.fromJson(dynamic json) {
    if (json['meals'] != null) {
      meals = [];
      json['meals'].forEach((v) {
        meals?.add(Meals.fromJson(v));
      });
    }
  }
  List<Meals>? meals;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (meals != null) {
      map['meals'] = meals?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class Meals {
  Meals({
    this.strMeal,
    this.strMealThumb,
    this.idMeal,
    this.strCategory,
    this.strInstructions});

  Meals.fromJson(dynamic json) {
    strMeal = json['strMeal'];
    strMealThumb = json['strMealThumb'];
    idMeal = json['idMeal'];
    strCategory = json['strCategory'];
    strInstructions = json['strInstructions'];
  }

  String? strMeal;
  String? strMealThumb;
  String? idMeal;
  String? strCategory;
  String? strInstructions;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['strMeal'] = strMeal;
    map['strMealThumb'] = strMealThumb;
    map['idMeal'] = idMeal;
    map['strCategory'] = strCategory;
    map['strInstructions'] = strInstructions;
    return map;
  }
}

const String tableName = "favoriteMeal";

class MealFields {
  static const String idMeal = "idMeal";
  static const String strMeal = "strMeal";
  static const String strInstructions = "strInstructions";
  static const String strCategory = "strCategory";
  static const String strMealThumb = "strMealThumb";
}
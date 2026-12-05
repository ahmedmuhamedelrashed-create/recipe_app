import 'package:recipe_app/features/recipes/data/models/recipe_model.dart';

Map<String, dynamic> recipeJson({
  int id = 1,
  String name = 'Classic Margherita Pizza',
  List<String> ingredients = const ['Pizza dough', 'Tomato sauce', 'Fresh basil leaves'],
  String cuisine = 'Italian',
  List<String> tags = const ['Pizza', 'Italian'],
}) =>
    {
      'id': id,
      'name': name,
      'ingredients': ingredients,
      'instructions': ['Roll out the dough.', 'Bake.'],
      'prepTimeMinutes': 20,
      'cookTimeMinutes': 15,
      'servings': 4,
      'difficulty': 'Easy',
      'cuisine': cuisine,
      'caloriesPerServing': 300,
      'tags': tags,
      'image': 'https://cdn.dummyjson.com/recipe-images/$id.webp',
      'rating': 4.6,
      'reviewCount': 98,
      'mealType': ['Dinner'],
    };

RecipeModel recipe({int id = 1, String name = 'Classic Margherita Pizza', List<String>? ingredients, String cuisine = 'Italian', List<String>? tags}) =>
    RecipeModel.fromJson(recipeJson(
      id: id,
      name: name,
      ingredients: ingredients ?? const ['Pizza dough', 'Tomato sauce', 'Fresh basil leaves'],
      cuisine: cuisine,
      tags: tags ?? const ['Pizza', 'Italian'],
    ));

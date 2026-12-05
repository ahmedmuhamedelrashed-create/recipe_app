import '../../domain/entities/recipe.dart';
import '../../../../core/error/failures.dart';

/// Maps the DummyJSON recipe shape to [Recipe] and back.
///
/// [toJson] writes the same keys the API uses, so one parser reads both the
/// network response and the Hive cache. If you ever change the cache shape,
/// bump the box name instead of migrating (see docs/caching.md).
class RecipeModel extends Recipe {
  const RecipeModel({
    required super.id,
    required super.name,
    required super.ingredients,
    required super.instructions,
    required super.prepTimeMinutes,
    required super.cookTimeMinutes,
    required super.servings,
    required super.difficulty,
    required super.cuisine,
    required super.caloriesPerServing,
    required super.tags,
    required super.imageUrl,
    required super.rating,
    required super.reviewCount,
    required super.mealTypes,
  });

  factory RecipeModel.fromEntity(Recipe r) => RecipeModel(
        id: r.id,
        name: r.name,
        ingredients: r.ingredients,
        instructions: r.instructions,
        prepTimeMinutes: r.prepTimeMinutes,
        cookTimeMinutes: r.cookTimeMinutes,
        servings: r.servings,
        difficulty: r.difficulty,
        cuisine: r.cuisine,
        caloriesPerServing: r.caloriesPerServing,
        tags: r.tags,
        imageUrl: r.imageUrl,
        rating: r.rating,
        reviewCount: r.reviewCount,
        mealTypes: r.mealTypes,
      );

  /// Throws [UnexpectedFailure] when required fields are missing or mistyped.
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    try {
      List<String> strings(String key) =>
          (json[key] as List? ?? const []).map((e) => e as String).toList();

      return RecipeModel(
        id: json['id'] as int,
        name: json['name'] as String,
        ingredients: strings('ingredients'),
        instructions: strings('instructions'),
        prepTimeMinutes: (json['prepTimeMinutes'] as num?)?.toInt() ?? 0,
        cookTimeMinutes: (json['cookTimeMinutes'] as num?)?.toInt() ?? 0,
        servings: (json['servings'] as num?)?.toInt() ?? 0,
        difficulty: json['difficulty'] as String? ?? '',
        cuisine: json['cuisine'] as String? ?? '',
        caloriesPerServing: (json['caloriesPerServing'] as num?)?.toInt() ?? 0,
        tags: strings('tags'),
        imageUrl: json['image'] as String? ?? '',
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
        mealTypes: strings('mealType'),
      );
    } on TypeError {
      throw const UnexpectedFailure();
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ingredients': ingredients,
        'instructions': instructions,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'servings': servings,
        'difficulty': difficulty,
        'cuisine': cuisine,
        'caloriesPerServing': caloriesPerServing,
        'tags': tags,
        'image': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'mealType': mealTypes,
      };
}

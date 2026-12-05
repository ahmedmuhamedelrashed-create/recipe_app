import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/core/error/failures.dart';
import 'package:recipe_app/features/recipes/data/models/recipe_model.dart';

import '../../support/fixtures.dart';

void main() {
  test('fromJson maps API fields, including prep time', () {
    final r = RecipeModel.fromJson(recipeJson());
    expect(r.name, 'Classic Margherita Pizza');
    expect(r.prepTimeMinutes, 20);
    expect(r.cookTimeMinutes, 15);
    expect(r.totalTimeMinutes, 35);
    expect(r.imageUrl, endsWith('/1.webp'));
    expect(r.mealTypes, ['Dinner']);
  });

  test('toJson then fromJson round-trips (the cache relies on this)', () {
    final original = recipe();
    expect(RecipeModel.fromJson(original.toJson()), original);
  });

  test('missing optional numbers default to 0', () {
    final json = recipeJson()..remove('prepTimeMinutes');
    expect(RecipeModel.fromJson(json).prepTimeMinutes, 0);
  });

  test('wrong types become UnexpectedFailure', () {
    final json = recipeJson()..['name'] = 42;
    expect(() => RecipeModel.fromJson(json), throwsA(isA<UnexpectedFailure>()));
  });
}

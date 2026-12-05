import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/features/recipes/domain/entities/recipe_filter.dart';

import '../../support/fixtures.dart';

void main() {
  final pizza = recipe();
  final stirFry = recipe(
    id: 2,
    name: 'Vegetarian Stir-Fry',
    ingredients: ['Tofu, cubed', 'Garlic, minced', 'Soy sauce'],
    cuisine: 'Asian',
    tags: ['Vegetarian'],
  );

  test('empty filter matches everything', () {
    const filter = RecipeFilter();
    expect(filter.isEmpty, isTrue);
    expect([pizza, stirFry].where(filter.matches), hasLength(2));
  });

  test('query matches name, cuisine and tags, ignoring case', () {
    expect(const RecipeFilter(query: 'STIR').matches(stirFry), isTrue);
    expect(const RecipeFilter(query: 'asian').matches(stirFry), isTrue);
    expect(const RecipeFilter(query: 'vegetarian').matches(stirFry), isTrue);
    expect(const RecipeFilter(query: 'stir').matches(pizza), isFalse);
  });

  test('ingredient term matches inside an ingredient line', () {
    expect(const RecipeFilter(ingredients: ['garlic']).matches(stirFry), isTrue);
    expect(const RecipeFilter(ingredients: ['garlic']).matches(pizza), isFalse);
  });

  test('all ingredient terms must match (AND)', () {
    expect(const RecipeFilter(ingredients: ['tofu', 'soy']).matches(stirFry), isTrue);
    expect(const RecipeFilter(ingredients: ['tofu', 'basil']).matches(stirFry), isFalse);
  });

  test('query and ingredients combine with AND', () {
    const filter = RecipeFilter(query: 'pizza', ingredients: ['tofu']);
    expect(filter.matches(pizza), isFalse);
    expect(filter.matches(stirFry), isFalse);
  });
}

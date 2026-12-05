import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipe_app/features/favourites/domain/favourites_repository.dart';
import 'package:recipe_app/features/recipes/domain/entities/recipe.dart';
import 'package:recipe_app/features/favourites/presentation/cubit/favourites_cubit.dart';
import 'package:recipe_app/features/favourites/presentation/pages/favourites_page.dart';
import 'package:recipe_app/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:recipe_app/l10n/app_localizations.dart';
import 'package:recipe_app/l10n/localization_delegates.dart';

import '../support/fixtures.dart';

class _InMemoryFavourites implements FavouritesRepository {
  final _items = <Recipe>[];
  @override
  List<Recipe> getAll() => List.of(_items);
  @override
  Future<void> add(Recipe recipe) async => _items.insert(0, recipe);
  @override
  Future<void> remove(int id) async => _items.removeWhere((r) => r.id == id);
}

void main() {
  late FavouritesCubit favourites;

  setUp(() => favourites = FavouritesCubit(_InMemoryFavourites()));
  tearDown(() => favourites.close());

  Widget host(Locale locale, Widget child) => BlocProvider.value(
        value: favourites,
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: child,
        ),
      );

  testWidgets('empty favourites in English is LTR', (tester) async {
    await tester.pumpWidget(host(const Locale('en'), const FavouritesPage()));
    expect(find.text('No favourites yet'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(FavouritesPage))), TextDirection.ltr);
  });

  testWidgets('empty favourites in Arabic is translated and RTL', (tester) async {
    await tester.pumpWidget(host(const Locale('ar'), const FavouritesPage()));
    expect(find.text('لا توجد مفضلة بعد'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(FavouritesPage))), TextDirection.rtl);
  });

  testWidgets('recipe card shows prep time and toggles the favourite heart', (tester) async {
    await tester.pumpWidget(host(const Locale('en'), Scaffold(body: RecipeCard(recipe()))));
    expect(find.text('Prep: 20 min'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(favourites.state.isFavourite(1), isTrue);
  });
}

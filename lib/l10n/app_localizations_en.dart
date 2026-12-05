// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Recipes';

  @override
  String get tabRecipes => 'Recipes';

  @override
  String get tabFavourites => 'Favourites';

  @override
  String get tabSettings => 'Settings';

  @override
  String get searchHint => 'Search recipes, cuisines, tags';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterByIngredients => 'Filter by ingredients';

  @override
  String get ingredientInputHint => 'Add an ingredient, e.g. garlic';

  @override
  String get add => 'Add';

  @override
  String get done => 'Done';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get matchAllNote => 'Recipes must contain every ingredient listed.';

  @override
  String get noResultsTitle => 'No recipes match';

  @override
  String get noResultsBody => 'Try removing a search word or an ingredient.';

  @override
  String get favouritesEmptyTitle => 'No favourites yet';

  @override
  String get favouritesEmptyBody =>
      'Tap the heart on a recipe to save it on this device.';

  @override
  String get retry => 'Try again';

  @override
  String staleBanner(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Can\'t reach the server. Showing recipes saved on $dateString.';
  }

  @override
  String get errNetwork => 'No internet connection.';

  @override
  String errServer(int code) {
    return 'The recipe server had a problem (code $code).';
  }

  @override
  String get errRateLimited =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get errNotFound => 'This recipe doesn\'t exist.';

  @override
  String get errUnexpected => 'The recipe data couldn\'t be read.';

  @override
  String get prepTime => 'Prep';

  @override
  String get cookTime => 'Cook';

  @override
  String get totalTime => 'Total';

  @override
  String get servings => 'Servings';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get calories => 'Calories';

  @override
  String kcalPerServing(int count) {
    return '$count kcal';
  }

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get instructions => 'Instructions';

  @override
  String get addToFavourites => 'Add to favourites';

  @override
  String get removeFromFavourites => 'Remove from favourites';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get contentLanguageNote =>
      'Recipe content comes from the API in English only.';
}

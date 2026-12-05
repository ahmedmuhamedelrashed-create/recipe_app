import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/favourites/presentation/pages/favourites_page.dart';
import '../../features/recipes/presentation/pages/recipe_detail_page.dart';
import '../../features/recipes/presentation/pages/recipes_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import 'app_shell.dart';

abstract final class Routes {
  static const recipes = '/recipes';
  static const favourites = '/favourites';
  static const settings = '/settings';
  static String recipe(int id) => '/recipe/$id';
}

GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.recipes,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.recipes, builder: (_, _) => const RecipesPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.favourites, builder: (_, _) => const FavouritesPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.settings, builder: (_, _) => const SettingsPage()),
          ]),
        ],
      ),
      // Outside the shell so the detail screen covers the bottom bar.
      GoRoute(
        path: '/recipe/:id',
        parentNavigatorKey: rootKey,
        builder: (_, state) =>
            RecipeDetailPage(recipeId: int.parse(state.pathParameters['id']!)),
        redirect: (_, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
                ? Routes.recipes
                : null,
      ),
    ],
  );
}

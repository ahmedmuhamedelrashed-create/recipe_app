import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/recipe.dart';
import 'favourite_button.dart';
import 'recipe_image.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard(this.recipe, {super.key});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: () => context.push(Routes.recipe(recipe.id)),
        child: Row(
          children: [
            RecipeImage(recipe.imageUrl, size: 104),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(recipe.cuisine, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Text('${l10n.prepTime}: ${l10n.minutes(recipe.prepTimeMinutes)}',
                          style: theme.textTheme.labelMedium),
                    ]),
                  ],
                ),
              ),
            ),
            FavouriteButton(recipe),
          ],
        ),
      ),
    );
  }
}

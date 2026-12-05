import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../../domain/entities/recipe.dart';
import '../cubit/recipe_detail_cubit.dart';
import '../widgets/favourite_button.dart';
import '../widgets/recipe_image.dart';

class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({super.key, required this.recipeId});

  final int recipeId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<RecipeDetailCubit>()
        ..load(
          recipeId,
          savedCopy: context.read<FavouritesCubit>().state.byId(recipeId),
        ),
      child: BlocBuilder<RecipeDetailCubit, RecipeDetailState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context);
          if (state.recipe case final recipe?) {
            return _RecipeDetailView(recipe);
          }
          return Scaffold(
            appBar: AppBar(),
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : MessageView(
                    icon: Icons.error_outline,
                    title: failureMessage(l10n, state.failure),
                    actionLabel: state.failure is NotFoundFailure ? null : l10n.retry,
                    onAction: () => context.read<RecipeDetailCubit>().load(
                          recipeId,
                          savedCopy: context.read<FavouritesCubit>().state.byId(recipeId),
                        ),
                  ),
          );
        },
      ),
    );
  }
}

class _RecipeDetailView extends StatelessWidget {
  const _RecipeDetailView(this.recipe);

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            actions: [FavouriteButton(recipe)],
            flexibleSpace: FlexibleSpaceBar(
              background: RecipeImage(recipe.imageUrl),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(children: [
              Text(recipe.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star, size: 18, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${recipe.rating} (${recipe.reviewCount}) · ${recipe.cuisine}'),
              ]),
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _InfoChip(Icons.timer_outlined, l10n.prepTime, l10n.minutes(recipe.prepTimeMinutes)),
                _InfoChip(Icons.local_fire_department_outlined, l10n.cookTime, l10n.minutes(recipe.cookTimeMinutes)),
                _InfoChip(Icons.schedule, l10n.totalTime, l10n.minutes(recipe.totalTimeMinutes)),
                _InfoChip(Icons.people_outline, l10n.servings, '${recipe.servings}'),
                _InfoChip(Icons.speed, l10n.difficulty, _difficulty(l10n, recipe.difficulty)),
                _InfoChip(Icons.bolt_outlined, l10n.calories, l10n.kcalPerServing(recipe.caloriesPerServing)),
              ]),
              const SizedBox(height: 24),
              Text(l10n.ingredients, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final line in recipe.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('•  '),
                    Expanded(child: Text(line)),
                  ]),
                ),
              const SizedBox(height: 24),
              Text(l10n.instructions, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final (i, step) in recipe.instructions.indexed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                  title: Text(step),
                ),
            ]),
          ),
        ],
      ),
    );
  }

  /// The API sends English words; unknown values are shown as received.
  String _difficulty(AppLocalizations l10n, String value) => switch (value) {
        'Easy' => l10n.difficultyEasy,
        'Medium' => l10n.difficultyMedium,
        'Hard' => l10n.difficultyHard,
        _ => value,
      };
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: theme.textTheme.labelSmall),
          Text(value, style: theme.textTheme.titleSmall),
        ]),
      ]),
    );
  }
}

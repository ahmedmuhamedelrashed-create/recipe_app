import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/recipe_list_cubit.dart';
import '../widgets/ingredient_filter_sheet.dart';
import '../widgets/recipe_card.dart';

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecipeListCubit>()..load(),
      child: const _RecipesView(),
    );
  }
}

class _RecipesView extends StatelessWidget {
  const _RecipesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: BlocBuilder<RecipeListCubit, RecipeListState>(
        builder: (context, state) {
          // No data at all yet: full-screen loading or error.
          if (state.catalog == null) {
            return state.status == ListStatus.failure
                ? MessageView(
                    icon: Icons.cloud_off,
                    title: failureMessage(l10n, state.failure),
                    actionLabel: l10n.retry,
                    onAction: () => context.read<RecipeListCubit>().load(forceRefresh: true),
                  )
                : const Center(child: CircularProgressIndicator());
          }
          final recipes = state.visible;
          return Column(
            children: [
              const _SearchRow(),
              if (state.filter.ingredients.isNotEmpty) const _IngredientChips(),
              if (state.isStale)
                MaterialBanner(
                  content: Text(l10n.staleBanner(state.catalog!.fetchedAt)),
                  leading: const Icon(Icons.cloud_off),
                  actions: [
                    TextButton(
                      onPressed: () => context.read<RecipeListCubit>().load(forceRefresh: true),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<RecipeListCubit>().load(forceRefresh: true),
                  // A ListView even when empty, so pull-to-refresh still works.
                  child: recipes.isEmpty
                      ? ListView(children: [
                          SizedBox(
                            height: 360,
                            child: MessageView(
                              icon: Icons.search_off,
                              title: l10n.noResultsTitle,
                              body: l10n.noResultsBody,
                              actionLabel: l10n.clearFilters,
                              onAction: context.read<RecipeListCubit>().clearFilters,
                            ),
                          ),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: recipes.length,
                          itemBuilder: (_, i) => RecipeCard(recipes[i]),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SearchRow extends StatefulWidget {
  const _SearchRow();

  @override
  State<_SearchRow> createState() => _SearchRowState();
}

class _SearchRowState extends State<_SearchRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<RecipeListCubit>();
    final ingredientCount = context.select<RecipeListCubit, int>(
      (c) => c.state.filter.ingredients.length,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(children: [
        Expanded(
          child: SearchBar(
            controller: _controller,
            hintText: l10n.searchHint,
            leading: const Icon(Icons.search),
            onChanged: cubit.setQuery,
            trailing: [
              IconButton(
                tooltip: l10n.clearSearch,
                icon: const Icon(Icons.close),
                onPressed: () {
                  _controller.clear();
                  cubit.setQuery('');
                },
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.filterByIngredients,
          icon: Badge(
            isLabelVisible: ingredientCount > 0,
            label: Text('$ingredientCount'),
            child: const Icon(Icons.tune),
          ),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: const IngredientFilterSheet(),
            ),
          ),
        ),
      ]),
    );
  }
}

class _IngredientChips extends StatelessWidget {
  const _IngredientChips();

  @override
  Widget build(BuildContext context) {
    final ingredients = context.select<RecipeListCubit, List<String>>(
      (c) => c.state.filter.ingredients,
    );
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final i in ingredients)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InputChip(
                label: Text(i),
                onDeleted: () => context.read<RecipeListCubit>().removeIngredient(i),
              ),
            ),
        ],
      ),
    );
  }
}

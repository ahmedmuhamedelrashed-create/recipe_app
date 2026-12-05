import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../recipes/presentation/widgets/recipe_card.dart';
import '../cubit/favourites_cubit.dart';

class FavouritesPage extends StatelessWidget {
  const FavouritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabFavourites)),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) => state.recipes.isEmpty
            ? MessageView(
                icon: Icons.favorite_border,
                title: l10n.favouritesEmptyTitle,
                body: l10n.favouritesEmptyBody,
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: state.recipes.length,
                itemBuilder: (_, i) => RecipeCard(state.recipes[i]),
              ),
      ),
    );
  }
}

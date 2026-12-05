import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../../domain/entities/recipe.dart';

class FavouriteButton extends StatelessWidget {
  const FavouriteButton(this.recipe, {super.key});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isFavourite = context.select<FavouritesCubit, bool>(
      (c) => c.state.isFavourite(recipe.id),
    );
    return IconButton(
      tooltip: isFavourite ? l10n.removeFromFavourites : l10n.addToFavourites,
      icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
      color: isFavourite ? Theme.of(context).colorScheme.error : null,
      onPressed: () => context.read<FavouritesCubit>().toggle(recipe),
    );
  }
}

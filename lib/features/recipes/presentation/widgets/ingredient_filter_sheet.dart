import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../cubit/recipe_list_cubit.dart';

/// Open with `showModalBottomSheet`, passing a `BlocProvider.value` for the
/// page's cubit (the sheet lives in a different route and can't see it).
class IngredientFilterSheet extends StatefulWidget {
  const IngredientFilterSheet({super.key});

  @override
  State<IngredientFilterSheet> createState() => _IngredientFilterSheetState();
}

class _IngredientFilterSheetState extends State<IngredientFilterSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<RecipeListCubit>().addIngredient(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ingredients = context.select<RecipeListCubit, List<String>>(
      (c) => c.state.filter.ingredients,
    );
    return Padding(
      // Keep the field above the keyboard.
      padding: EdgeInsets.fromLTRB(
        16, 8, 16, 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.filterByIngredients, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l10n.matchAllNote, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: l10n.ingredientInputHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _submit, child: Text(l10n.add)),
          ]),
          if (ingredients.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final i in ingredients)
                  InputChip(
                    label: Text(i),
                    onDeleted: () =>
                        context.read<RecipeListCubit>().removeIngredient(i),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.done),
            ),
          ),
        ],
      ),
    );
  }
}

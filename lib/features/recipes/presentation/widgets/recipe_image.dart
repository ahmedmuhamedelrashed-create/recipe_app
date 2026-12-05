import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Images are cached on disk by cached_network_image, separately from the
/// Hive data cache, so a recipe seen once keeps its picture offline.
class RecipeImage extends StatelessWidget {
  const RecipeImage(this.url, {super.key, this.size, this.fit = BoxFit.cover});

  final String url;
  final double? size;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.restaurant, color: Theme.of(context).colorScheme.outline),
    );
    return SizedBox(
      width: size,
      height: size,
      child: url.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              fit: fit,
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}

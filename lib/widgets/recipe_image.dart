// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Network image with a friendly placeholder while loading and an icon
/// fallback if the image cannot be loaded, so broken image URLs never
/// show a red error box.
class RecipeImage extends StatelessWidget {
  const RecipeImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (url.isEmpty) return _fallback(scheme);
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(),
        );
      },
      errorBuilder: (context, error, stackTrace) => _fallback(scheme),
    );
  }

  Widget _fallback(ColorScheme scheme) {
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, size: 48, color: scheme.onSurfaceVariant),
    );
  }
}

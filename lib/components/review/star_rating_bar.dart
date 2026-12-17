import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Read-only row of 5 stars with half-star support.
class StarRatingBar extends StatelessWidget {
  const StarRatingBar({
    super.key,
    required this.rating,
    this.size = 16,
    this.semanticLabel,
  });

  final double rating;
  final double size;

  /// When null the row is excluded from semantics (caller labels it).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final IconData icon;
        if (rating >= i + 1) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }
        return Icon(icon, color: colors.star, size: size);
      }),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: row);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: row),
    );
  }
}

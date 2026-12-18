import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Square product thumbnail for order rows. Empty or broken URLs show a
/// neutral placeholder icon. Decorative: excluded from semantics.
class OrderThumbnail extends StatelessWidget {
  const OrderThumbnail({super.key, required this.url, this.size = 56});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final placeholder = ColoredBox(
      color: colors.surfaceMuted,
      child: Center(
        child: Icon(
          Icons.inventory_2_outlined,
          color: colors.textMuted,
          size: AppSizes.iconMd,
        ),
      ),
    );
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadii.smAll,
        child: SizedBox(
          width: size,
          height: size,
          child: url.isEmpty
              ? placeholder
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => placeholder,
                ),
        ),
      ),
    );
  }
}

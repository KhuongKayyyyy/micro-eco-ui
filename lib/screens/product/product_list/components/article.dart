import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/model/article/article_model.dart';

class Article extends StatelessWidget {
  const Article({super.key, required this.article, this.onTap});

  final ArticleModel article;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Container(
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadii.mdAll,
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                offset: Offset(0, 2),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: AspectRatio(
                  aspectRatio: 1.8,
                  child: Image.network(
                    article.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: context.appColors.border,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: context.appColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: AppText(
                    text: article.name,
                    style: context.appText.bodyMedium,
                    fontWeight: FontWeight.w600,
                    color: context.appColors.textPrimary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

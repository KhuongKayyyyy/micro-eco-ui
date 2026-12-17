import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/model/product/product_detail_model.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class ProductDetailHeader extends StatefulWidget {
  const ProductDetailHeader({
    super.key,
    required this.detail,
    this.selectedColorImage,
    this.onSpecsTap,
    this.onCompareTap,
    this.isInCompare = false,
  });

  final ProductDetailModel detail;
  final String? selectedColorImage;

  /// Scrolls to the spec table.
  final VoidCallback? onSpecsTap;
  /// Adds/removes this product from the compare tray.
  final VoidCallback? onCompareTap;
  final bool isInCompare;

  @override
  State<ProductDetailHeader> createState() => _ProductDetailHeaderState();
}

class _ProductDetailHeaderState extends State<ProductDetailHeader> {
  static const int _videoSelection = -1;

  int _selectedItem = 0;
  String? _activeImage;
  String? _selectedYoutubeVideoId;
  YoutubePlayerController? _youtubeController;

  List<String> get _images => widget.detail.images;

  bool get _isVideoSelected => _selectedItem == _videoSelection;

  int get _safeImageIndex {
    if (_images.isEmpty) return 0;
    final idx = _selectedItem < 0 ? 0 : _selectedItem;
    if (idx >= _images.length) return 0;
    return idx;
  }

  @override
  void initState() {
    super.initState();
    _activeImage = _defaultImageFromColorOrGallery();
    if (_images.isEmpty) {
      _selectedItem = _videoSelection;
    }
  }

  @override
  void didUpdateWidget(covariant ProductDetailHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.id != widget.detail.id) {
      _selectedItem = 0;
      _activeImage = _defaultImageFromColorOrGallery();
      _selectedYoutubeVideoId = null;
      _youtubeController?.close();
      _youtubeController = null;
      return;
    }

    if (oldWidget.selectedColorImage != widget.selectedColorImage) {
      final newColorImage = widget.selectedColorImage?.trim() ?? '';
      if (newColorImage.isNotEmpty) {
        _activeImage = newColorImage;
        final matchedIndex = _images.indexOf(newColorImage);
        if (matchedIndex >= 0) {
          _selectedItem = matchedIndex;
        }
      } else if (_activeImage == null || _activeImage!.trim().isEmpty) {
        _activeImage = _defaultImageFromColorOrGallery();
      }
    }
  }

  @override
  void dispose() {
    _youtubeController?.close();
    super.dispose();
  }

  void _nextImage() {
    if (_images.isEmpty) return;
    setState(() {
      final current = _safeImageIndex;
      final next = (current + 1) % _images.length;
      _selectedItem = next;
      _activeImage = _images[next];
    });
  }

  void _prevImage() {
    if (_images.isEmpty) return;
    setState(() {
      final current = _safeImageIndex;
      final prev = (current - 1 + _images.length) % _images.length;
      _selectedItem = prev;
      _activeImage = _images[prev];
    });
  }

  void _showVideoInsideFrame(BuildContext context) {
    final raw = widget.detail.videoUrl?.trim() ?? '';
    if (raw.isEmpty) {
      Get.snackbar(
        context.tr('productDetail.noticeTitle'),
        context.tr('productDetail.noVideo'),
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final videoId = _youtubeVideoId(raw);
    if (videoId == null || videoId.isEmpty) {
      Get.snackbar(
        context.tr('productDetail.noticeTitle'),
        context.tr('productDetail.invalidYoutubeLink'),
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    _youtubeController?.close();
    _youtubeController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(mute: false),
    );
    setState(() {
      _selectedYoutubeVideoId = videoId;
      _selectedItem = _videoSelection;
    });
  }

  String? _youtubeVideoId(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return null;

    String? id;
    if (uri.host.contains('youtu.be')) {
      id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    } else if (uri.host.contains('youtube.com')) {
      id = uri.queryParameters['v'];
      if ((id == null || id.isEmpty) && uri.pathSegments.isNotEmpty) {
        final first = uri.pathSegments.first;
        if (first == 'shorts' && uri.pathSegments.length > 1) {
          id = uri.pathSegments[1];
        } else if (first == 'embed' && uri.pathSegments.length > 1) {
          id = uri.pathSegments[1];
        }
      }
    }

    if (id == null || id.trim().isEmpty) return null;
    return id.trim();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _images.isNotEmpty;
    final currentImage = _activeImage?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 189,
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: AppRadii.mdAll,
            border: Border.all(color: context.appColors.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: AppRadii.mdAll,
                  child: _isVideoSelected && _selectedYoutubeVideoId != null
                      ? YoutubePlayer(
                          key: ValueKey(_selectedYoutubeVideoId),
                          controller: _youtubeController!,
                        )
                      : hasImage
                      ? AnimatedSwitcher(
                          duration: AppMotion.duration(
                            context,
                            AppMotion.medium,
                          ),
                          switchInCurve: AppMotion.curve,
                          child: Image.network(
                            currentImage,
                            key: ValueKey(currentImage),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.image_not_supported_outlined,
                              size: 27,
                              color: context.appColors.textMuted,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.image_not_supported_outlined,
                          size: 27,
                          color: context.appColors.textMuted,
                        ),
                ),
              ),
              Positioned(
                left: 0,
                child: _ArrowButton(
                  icon: Icons.chevron_left,
                  tooltip: context.tr('productDetail.previousImage'),
                  onTap: _prevImage,
                ),
              ),
              Positioned(
                right: 0,
                child: _ArrowButton(
                  icon: Icons.chevron_right,
                  tooltip: context.tr('productDetail.nextImage'),
                  onTap: _nextImage,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        SizedBox(
          height: 43,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _OptionTile(
                icon: Icons.ondemand_video_outlined,
                text: context.tr('productDetail.video'),
                selected: _isVideoSelected,
                onTap: () => _showVideoInsideFrame(context),
              ),
              const SizedBox(width: 6),
              _OptionTile(
                icon: Icons.star_border_rounded,
                text: context.tr('productDetail.features'),
                selected: !_isVideoSelected,
                onTap: () => setState(() {
                  _selectedItem = _safeImageIndex;
                  if (hasImage) {
                    _activeImage = _images[_safeImageIndex];
                  }
                }),
              ),
              const SizedBox(width: 6),
              for (int i = 0; i < _images.length && i < 8; i++) ...[
                _ThumbTile(
                  image: _images[i],
                  selected: !_isVideoSelected && i == _safeImageIndex,
                  onTap: () => setState(() {
                    _selectedItem = i;
                    _activeImage = _images[i];
                  }),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 7),
        AppText(
          text: widget.detail.name,
          style: context.appText.bodySmall,
          fontWeight: FontWeight.w800,
          color: context.appColors.textPrimary,
          maxLines: 2,
        ),
        const SizedBox(height: 4),
        _RatingSummaryRow(
          average: widget.detail.averageRating,
          total: widget.detail.totalReviews,
        ),
        const SizedBox(height: 6),
        _HeaderActionRow(
          onSpecsTap: widget.onSpecsTap,
          onCompareTap: widget.onCompareTap,
          isInCompare: widget.isInCompare,
        ),
      ],
    );
  }

  String? _defaultImageFromColorOrGallery() {
    final colorImage = widget.selectedColorImage?.trim() ?? '';
    if (colorImage.isNotEmpty) return colorImage;
    if (_images.isNotEmpty) return _images.first;
    return null;
  }
}

class _HeaderActionRow extends StatelessWidget {
  const _HeaderActionRow({
    this.onSpecsTap,
    this.onCompareTap,
    this.isInCompare = false,
  });

  final VoidCallback? onSpecsTap;
  final VoidCallback? onCompareTap;
  final bool isInCompare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Favorite and Q&A are not wired yet (see plan, Phase 9 note).
        _HeaderActionItem(
          icon: Icons.favorite_border_rounded,
          text: context.tr('productDetail.favorite'),
        ),
        const _HeaderActionDivider(),
        _HeaderActionItem(
          icon: Icons.chat_bubble_outline_rounded,
          text: context.tr('productDetail.qna'),
        ),
        const _HeaderActionDivider(),
        _HeaderActionItem(
          icon: Icons.tune_rounded,
          text: context.tr('productDetail.specs'),
          onTap: onSpecsTap,
        ),
        const _HeaderActionDivider(),
        _HeaderActionItem(
          icon: isInCompare ? Icons.check_rounded : Icons.compare_arrows_rounded,
          text: context.tr(isInCompare ? 'compare.inTray' : 'compare.action'),
          tooltip: context.tr(isInCompare ? 'compare.remove' : 'compare.add'),
          onTap: onCompareTap,
          selected: isInCompare,
        ),
      ],
    );
  }
}

class _HeaderActionItem extends StatelessWidget {
  const _HeaderActionItem({
    required this.icon,
    required this.text,
    this.tooltip,
    this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String text;
  final String? tooltip;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      height: AppSizes.minTouchTarget,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: context.appColors.info),
          const SizedBox(width: 3),
          Flexible(
            child: AppText(
              text: text,
              style: context.appText.labelSmall,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: context.appColors.info,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return Expanded(child: content);
    return Expanded(
      child: Tooltip(
        message: tooltip ?? text,
        child: Semantics(
          button: true,
          selected: selected,
          label: tooltip ?? text,
          excludeSemantics: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.smAll,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderActionDivider extends StatelessWidget {
  const _HeaderActionDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      color: context.appColors.borderStrong,
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // 48dp hit area around a small visual circle.
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: AppSizes.minTouchTarget,
            height: AppSizes.minTouchTarget,
            child: Center(
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: context.appColors.surface.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                  border: Border.all(color: context.appColors.border),
                ),
                child: Icon(
                  icon,
                  size: AppSizes.iconSm,
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Average rating and review count from the detail response.
class _RatingSummaryRow extends StatelessWidget {
  const _RatingSummaryRow({required this.average, required this.total});

  final double? average;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (total <= 0 || average == null) {
      return Row(
        children: [
          Icon(Icons.star_border_rounded, color: colors.textMuted, size: 17),
          const SizedBox(width: 4),
          AppText(
            text: context.tr('productDetail.noReviewsYet'),
            style: context.appText.labelSmall,
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ],
      );
    }
    return Row(
      children: [
        Icon(Icons.star_rounded, color: colors.star, size: 17),
        const SizedBox(width: 4),
        AppText(
          text: average!.toStringAsFixed(1),
          style: context.appText.labelSmall,
          fontWeight: FontWeight.w800,
          color: colors.textPrimary,
        ),
        const SizedBox(width: 6),
        AppText(
          text: context.tr(
            'productDetail.reviewCount',
            namedArgs: {'count': '$total'},
          ),
          style: context.appText.labelSmall,
          fontWeight: FontWeight.w500,
          color: colors.textSecondary,
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.text,
    required this.selected,
    this.onTap,
  });

  final IconData icon;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdAll,
      child: Container(
        width: 60,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(
            color: selected ? context.appColors.info : context.appColors.border,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: context.appColors.textPrimary),
            const SizedBox(height: 2),
            Flexible(
              child: AppText(
                text: text,
                style: context.appText.labelSmall,
                fontWeight: FontWeight.w600,
                color: context.appColors.textPrimary,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbTile extends StatelessWidget {
  const _ThumbTile({required this.image, required this.selected, this.onTap});

  final String image;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdAll,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(
            color: selected ? context.appColors.info : context.appColors.border,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3.5),
          child: ClipRRect(
            borderRadius: AppRadii.smAll,
            child: Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Icon(
                Icons.image_not_supported_outlined,
                color: context.appColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

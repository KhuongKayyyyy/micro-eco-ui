import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Wraps a scrollable [child] and overlays a floating "back to top" button
/// once the user has scrolled more than [thresholdScreens] viewport heights.
class BackToTopScope extends StatefulWidget {
  const BackToTopScope({
    super.key,
    required this.controller,
    required this.child,
    this.thresholdScreens = 1.5,
  });

  final ScrollController controller;
  final Widget child;
  final double thresholdScreens;

  @override
  State<BackToTopScope> createState() => _BackToTopScopeState();
}

class _BackToTopScopeState extends State<BackToTopScope> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant BackToTopScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.controller.hasClients) return;
    final viewport = widget.controller.position.viewportDimension;
    final show = widget.controller.offset > viewport * widget.thresholdScreens;
    if (show != _visible) setState(() => _visible = show);
  }

  void _scrollToTop() {
    final reduceMotion = AppMotion.reduced(context);
    if (reduceMotion) {
      widget.controller.jumpTo(0);
      return;
    }
    widget.controller.animateTo(
      0,
      duration: AppMotion.slow,
      curve: AppMotion.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          right: 16,
          bottom: 16,
          child: IgnorePointer(
            ignoring: !_visible,
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: AppMotion.duration(context, AppMotion.fast),
              curve: AppMotion.curve,
              child: Material(
                color: context.appColors.surface,
                elevation: 3,
                shape: const CircleBorder(),
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  tooltip: context.tr('common.backToTop'),
                  icon: const Icon(Icons.keyboard_arrow_up_rounded),
                  color: context.appColors.textPrimary,
                  onPressed: _scrollToTop,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

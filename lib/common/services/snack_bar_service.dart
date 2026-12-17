import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class SnackBarService {
  SnackBarService._();

  /// Shows a snackbar. When [actionLabel] and [onAction] are given, the bar
  /// shows an action button (e.g. "Undo").
  static void showSnackBar(
    String text, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final context = Get.context;

    if (context != null) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          // Long enough to read an error message (WCAG timing guidance).
          duration: const Duration(seconds: 4),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction,
                )
              : null,
          content: AppText(
            text: text,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
      );
    }
  }
}

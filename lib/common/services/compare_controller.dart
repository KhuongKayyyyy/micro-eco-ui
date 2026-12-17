import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;

/// App-wide compare tray (Phase 8). Holds up to [maxItems] products in
/// memory; it is not persisted across app restarts.
class CompareController extends GetxService {
  static const int maxItems = 3;
  static const int minToCompare = 2;

  final items = <CompareTrayItem>[].obs;

  int get count => items.length;
  bool get isFull => items.length >= maxItems;
  bool get canCompare => items.length >= minToCompare;

  bool contains(String productId) =>
      items.any((e) => e.productId == productId);

  void remove(String productId) {
    items.removeWhere((e) => e.productId == productId);
  }

  void clear() => items.clear();

  /// Adds or removes [item]. Returns true when the item is in the tray after
  /// the call.
  Future<bool> toggle(CompareTrayItem item) async {
    if (contains(item.productId)) {
      remove(item.productId);
      return false;
    }
    return add(item);
  }

  /// Adds [item]. When the tray holds a product of another root category
  /// (only checked when both categories are known) the user is asked to
  /// replace the tray. Shows a snackbar when the tray is full.
  Future<bool> add(CompareTrayItem item) async {
    if (item.productId.trim().isEmpty) return false;
    if (contains(item.productId)) return true;

    if (_hasCategoryConflict(item)) {
      final replace = await _confirmReplace();
      if (replace != true) return false;
      items.assignAll([item]);
      return true;
    }

    if (isFull) {
      SnackBarService.showSnackBar(
        tr('compare.trayFull', namedArgs: {'count': '$maxItems'}),
      );
      return false;
    }

    items.add(item);
    return true;
  }

  /// Backfills the category of a tray item (e.g. once its PDP is loaded).
  void updateCategory(String productId, String? categoryId) {
    final id = (categoryId ?? '').trim();
    if (id.isEmpty) return;
    final index = items.indexWhere((e) => e.productId == productId);
    if (index < 0 || items[index].categoryId == id) return;
    final old = items[index];
    items[index] = CompareTrayItem(
      productId: old.productId,
      name: old.name,
      image: old.image,
      price: old.price,
      categoryId: id,
    );
  }

  void openCompare() {
    if (!canCompare) return;
    Get.toNamed(AppRoutes.compare);
  }

  bool _hasCategoryConflict(CompareTrayItem item) {
    final category = (item.categoryId ?? '').trim();
    if (category.isEmpty || items.isEmpty) return false;
    return items.any((e) {
      final other = (e.categoryId ?? '').trim();
      return other.isNotEmpty && other != category;
    });
  }

  Future<bool?> _confirmReplace() {
    return Get.dialog<bool>(
      Builder(
        builder: (context) => AlertDialog(
          title: Text(context.tr('compare.replaceTitle')),
          content: Text(
            context.tr(
              'compare.replaceMessage',
              namedArgs: {'count': '${items.length}'},
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(context.tr('compare.cancel')),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: Text(context.tr('compare.replaceConfirm')),
            ),
          ],
        ),
      ),
    );
  }
}

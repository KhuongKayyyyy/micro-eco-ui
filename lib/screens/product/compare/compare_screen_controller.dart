import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/compare_controller.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:get/get.dart' hide Trans;

/// One spec row of the compare table: a value per product (same order as
/// [CompareScreenController.products]); '' when the product lacks it.
class CompareRow {
  final String label;
  final List<String> values;

  const CompareRow({required this.label, required this.values});

  /// True when at least two products show a different value.
  bool get differs {
    final normalized = values.map((v) => v.trim().toLowerCase()).toSet();
    return normalized.length > 1;
  }
}

/// Rows of one attribute group.
class CompareGroup {
  final String title;
  final List<CompareRow> rows;

  const CompareGroup({required this.title, required this.rows});
}

class CompareScreenController extends GetxController {
  static const String _groupKeyPrefix = 'productDetail.specGroup';

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final products = <CompareProduct>[].obs;
  final highlightDifferences = true.obs;
  final onlyDifferences = false.obs;

  /// Product id whose "Add to cart" is running.
  final addingProductId = RxnString();

  CompareController get _tray => Get.find<CompareController>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({int retries = CompareController.maxItems}) async {
    final ids = _tray.items.map((e) => e.productId).toList();
    errorMessage.value = null;
    if (ids.length < CompareController.minToCompare) {
      products.clear();
      return;
    }
    isLoading.value = true;
    try {
      final result = await ProductService.compareProducts(ids);
      // The backend keeps the id order; map by id anyway to stay safe.
      final byId = {for (final p in result) p.id: p};
      products.assignAll([
        for (final id in ids)
          if (byId[id] != null) byId[id]!,
      ]);
      // Backfill the root category so the same-category rule works for
      // items added from product grids.
      for (final p in result) {
        _tray.updateCategory(p.id, p.categoryId);
      }
    } catch (e) {
      final error = AppException.from(e);
      if (error.isNotFound && retries > 0) {
        // 404 "Product not found: <id>": drop that id from the tray, retry.
        final unknown = compareUnknownId(error.serverMessage, ids);
        if (unknown != null) {
          _tray.remove(unknown);
          SnackBarService.showSnackBar(tr('compare.productRemoved'));
          isLoading.value = false;
          await load(retries: retries - 1);
          return;
        }
      }
      if (error.status == 400) {
        // Fewer than 2 / more than 3 ids, or different root categories.
        errorMessage.value = tr('compare.errorCategory');
      } else {
        errorMessage.value = error.isNetwork
            ? error.message
            : tr('compare.errorLoad');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Id from [ids] named in a backend 404 message, or null.
  static String? compareUnknownId(String? serverMessage, List<String> ids) {
    final message = serverMessage ?? '';
    if (message.isEmpty) return null;
    return ids.firstWhereOrNull((id) => id.isNotEmpty && message.contains(id));
  }

  void removeProduct(String productId) {
    _tray.remove(productId);
    products.removeWhere((p) => p.id == productId);
  }

  void openProduct(String productId) {
    Get.toNamed(AppRoutes.productDetail, parameters: {'productId': productId});
  }

  /// Adds the first in-stock SKU of [product] to the cart through the
  /// existing cart flow. Opens the PDP when no SKU can be picked.
  Future<void> addToCart(CompareProduct product) async {
    if (addingProductId.value != null) return;
    if (!Get.isRegistered<CartScreenController>()) {
      openProduct(product.id);
      return;
    }
    addingProductId.value = product.id;
    try {
      final detail = await ProductService.getProductDetailById(product.id);
      final variants = detail.variants;
      final inStock = variants.where(
        (v) => v.stockQuantity == null || v.stockQuantity! > 0,
      );
      if (variants.isNotEmpty && inStock.isEmpty) {
        SnackBarService.showSnackBar(tr('compare.outOfStock'));
        return;
      }
      final sku = inStock.isNotEmpty ? inStock.first.sku : '';
      final error = await Get.find<CartScreenController>().addToCart(
        productId: product.id,
        sku: sku,
      );
      SnackBarService.showSnackBar(
        error?.message ?? tr('productDetail.addedToCart'),
      );
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      addingProductId.value = null;
    }
  }

  /// Overview rows (brand, rating) followed by the attribute groups in the
  /// order they first appear.
  List<CompareGroup> get groups {
    final list = products.toList();
    if (list.isEmpty) return const [];

    final overview = CompareGroup(
      title: tr('compare.groupOverview'),
      rows: [
        CompareRow(
          label: tr('compare.rowBrand'),
          values: [for (final p in list) p.brandName],
        ),
        CompareRow(
          label: tr('compare.rowRating'),
          values: [
            for (final p in list)
              p.averageRating == null
                  ? ''
                  : p.averageRating!.toStringAsFixed(1),
          ],
        ),
      ],
    );

    // group title -> attribute name -> value per product
    final order = <String, List<String>>{};
    final values = <String, Map<String, List<String>>>{};
    for (int i = 0; i < list.length; i++) {
      for (final a in list[i].attributes) {
        if (a.value.isEmpty) continue;
        final group = a.group.isNotEmpty ? a.group : '$_groupKeyPrefix.other';
        final names = order.putIfAbsent(group, () => <String>[]);
        if (!names.contains(a.name)) names.add(a.name);
        final byName = values.putIfAbsent(group, () => {});
        final row = byName.putIfAbsent(
          a.name,
          () => List<String>.filled(list.length, ''),
        );
        row[i] = row[i].isEmpty ? a.value : '${row[i]}, ${a.value}';
      }
    }

    return [
      overview,
      for (final entry in order.entries)
        CompareGroup(
          title: entry.key.startsWith('$_groupKeyPrefix.')
              ? tr(entry.key)
              : entry.key,
          rows: [
            for (final name in entry.value)
              CompareRow(label: name, values: values[entry.key]![name]!),
          ],
        ),
    ];
  }
}

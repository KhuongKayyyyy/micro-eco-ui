import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/idempotency_key.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/address_service.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/data/service/payment_service.dart';
import 'package:ecommerce_app/data/service/shipping_service.dart';
import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:ecommerce_app/model/auth/user_profile_model.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:ecommerce_app/model/checkout/checkout_preview_model.dart';
import 'package:ecommerce_app/model/checkout/shipping_models.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Arguments passed to the order success screen.
class OrderSuccessArgs {
  const OrderSuccessArgs({
    required this.orderId,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
  });

  final String orderId;
  final num total;
  final String paymentMethod;

  /// The order `paymentStatus` re-read from the backend after checkout (and
  /// after the online payment confirm): PAID, PENDING, FAILED... Falls back
  /// to PENDING when the order could not be re-read.
  final String paymentStatus;
}

/// Two-step checkout (1 Info, 2 Payment) for the ticked cart rows.
class CheckoutScreenController extends GetxController {
  static const int stepInfo = 0;
  static const int stepPayment = 1;

  final step = stepInfo.obs;

  final isLoading = true.obs;
  final errorMessage = RxnString();

  final preview = Rxn<CheckoutPreviewModel>();
  final profile = Rxn<UserProfileModel>();
  final voucherCode = RxnString();

  final addresses = <UserAddressModel>[].obs;
  final selectedAddressId = RxnString();
  final isLoadingAddresses = false.obs;
  final isSavingAddress = false.obs;

  final providers = <ShippingProviderModel>[].obs;
  final selectedProviderCode = RxnString();

  /// Estimate of the selected provider (kept for the screen's Obx reads).
  final feeEstimate = Rxn<ShippingFeeEstimate>();

  /// Estimate per provider code for the selected address.
  final feeEstimates = <String, ShippingFeeEstimate>{}.obs;
  final isLoadingFee = false.obs;

  final itemsExpanded = false.obs;
  final noteController = TextEditingController();

  final paymentMethod = PaymentMethodCode.cod.obs;
  final isPlacingOrder = false.obs;

  final addressError = RxnString();
  final providerError = RxnString();

  /// Kept for retries of the same attempt; reset when the order inputs change.
  String? _checkoutKey;
  String? _paymentKey;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }

  UserAddressModel? get selectedAddress {
    final id = selectedAddressId.value;
    if (id == null) return null;
    return addresses.firstWhereOrNull((e) => e.id == id);
  }

  ShippingProviderModel? get selectedProvider {
    final code = selectedProviderCode.value;
    if (code == null) return null;
    return providers.firstWhereOrNull((e) => e.code == code);
  }

  /// Fee of the chosen provider. Falls back to the preview fee while no
  /// estimate is loaded.
  num get shippingFee =>
      feeEstimate.value?.shippingFee ?? preview.value?.shippingFee ?? 0;

  num get subtotal => preview.value?.subtotal ?? 0;
  num get voucherDiscount => preview.value?.voucherDiscount ?? 0;

  num get total {
    final value =
        math.max<num>(0, subtotal - voucherDiscount) + shippingFee;
    return value < 0 ? 0 : value;
  }

  ShippingFeeEstimate? estimateFor(String providerCode) =>
      feeEstimates[providerCode];

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait<dynamic>([
        CartService.previewCheckout(),
        CartService.getCart(),
        AuthService().getMe(),
        ShippingService.getProviders(),
        AddressService.getMyAddresses(),
      ]);
      final previewResult = results[0] as CheckoutPreviewModel;
      final cart = results[1] as CartModel;
      profile.value = results[2] as UserProfileModel;
      providers.assignAll(results[3] as List<ShippingProviderModel>);
      addresses.assignAll(results[4] as List<UserAddressModel>);

      preview.value = previewResult;
      voucherCode.value = cart.voucherCode;

      if (previewResult.items.isEmpty) {
        errorMessage.value = tr('checkout.noItems');
        return;
      }
      if (providers.isNotEmpty) {
        selectedProviderCode.value = providers.first.code;
      }
      final initial = addresses.firstWhereOrNull(
            (e) => e.id == previewResult.shippingAddressId,
          ) ??
          addresses.firstOrNull;
      if (initial != null) await selectAddress(initial, silent: true);
    } catch (e) {
      errorMessage.value = AppException.from(e).message;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> reloadAddresses() async {
    isLoadingAddresses.value = true;
    try {
      addresses.assignAll(await AddressService.getMyAddresses());
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  /// Picks [address] for the order, stores it on the cart and refreshes the
  /// fee estimates of every provider for its city/district.
  Future<void> selectAddress(
    UserAddressModel address, {
    bool silent = false,
  }) async {
    selectedAddressId.value = address.id;
    addressError.value = null;
    _resetKeys();
    try {
      await AddressService.selectCartShippingAddress(address.id);
    } catch (e) {
      if (!silent) SnackBarService.showSnackBar(AppException.from(e).message);
    }
    await _loadFee(address);
  }

  /// One estimate per provider (fee and ETA differ per carrier). A failed
  /// provider is left out; its tile shows no price.
  Future<void> _loadFee(UserAddressModel address) async {
    isLoadingFee.value = true;
    try {
      final codes = providers.map((e) => e.code).toList();
      final results = await Future.wait(
        codes.map((code) async {
          try {
            return await ShippingService.estimateFee(
              weight: preview.value?.totalQuantity,
              province: address.city,
              district: address.district,
              providerCode: code,
            );
          } catch (_) {
            return null;
          }
        }),
      );
      final map = <String, ShippingFeeEstimate>{};
      for (var i = 0; i < codes.length; i++) {
        final estimate = results[i];
        if (estimate != null) map[codes[i]] = estimate;
      }
      feeEstimates.assignAll(map);
      _syncSelectedEstimate();
    } finally {
      isLoadingFee.value = false;
    }
  }

  void _syncSelectedEstimate() {
    final code = selectedProviderCode.value;
    feeEstimate.value = code == null ? null : feeEstimates[code];
  }

  void selectProvider(String code) {
    selectedProviderCode.value = code;
    providerError.value = null;
    _syncSelectedEstimate();
    _resetKeys();
  }

  void selectPaymentMethod(String method) {
    paymentMethod.value = method;
    _resetKeys();
  }

  void toggleItems() => itemsExpanded.toggle();

  /// Opens the address form, which saves the address on the backend and
  /// returns it; the list is reloaded and the new address selected.
  Future<void> addAddress() async {
    final saved = await Get.toNamed(AppRoutes.addAddress);
    if (saved is! UserAddressModel) return;
    isSavingAddress.value = true;
    try {
      await reloadAddresses();
      final match = addresses.firstWhereOrNull((e) => e.id == saved.id);
      if (match == null) addresses.add(saved);
      await selectAddress(match ?? saved);
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    } finally {
      isSavingAddress.value = false;
    }
  }

  /// Step 1 -> Step 2 after validating address and provider.
  void continueToPayment() {
    var ok = true;
    if (selectedAddress == null) {
      addressError.value = tr('checkout.addressRequired');
      ok = false;
    }
    if (selectedProvider == null) {
      providerError.value = tr('checkout.providerRequired');
      ok = false;
    }
    if (ok) step.value = stepPayment;
  }

  /// Back arrow / system back: Step 2 returns to Step 1, Step 1 leaves.
  bool handleBack() {
    if (step.value == stepPayment && !isPlacingOrder.value) {
      step.value = stepInfo;
      return false;
    }
    return !isPlacingOrder.value;
  }

  void _resetKeys() {
    _checkoutKey = null;
    _paymentKey = null;
  }

  Future<void> placeOrder() async {
    if (isPlacingOrder.value) return;
    final address = selectedAddress;
    final previewValue = preview.value;
    if (address == null || previewValue == null || selectedProvider == null) {
      step.value = stepInfo;
      continueToPayment();
      return;
    }
    isPlacingOrder.value = true;
    _checkoutKey ??= generateIdempotencyKey();
    final method = paymentMethod.value;
    try {
      final order = await OrderService.checkout(
        items: [
          for (final item in previewValue.items)
            CheckoutItemRequest(
              productId: item.productId,
              sku: item.sku,
              quantity: item.quantity,
            ),
        ],
        shippingAddressId: address.id,
        paymentMethod: method,
        shippingFee: shippingFee,
        discount: voucherDiscount,
        note: noteController.text,
        shippingProvider: selectedProviderCode.value,
        idempotencyKey: _checkoutKey!,
      );

      if (method == PaymentMethodCode.online) {
        await _payOnline(order.orderId, order.total);
      }
      final paymentStatus = await _readPaymentStatus(
        order.orderId,
        fallback: order.paymentStatus,
      );

      await _refreshCart();
      _resetKeys();
      Get.offNamed(
        AppRoutes.orderSuccess,
        arguments: OrderSuccessArgs(
          orderId: order.orderId,
          total: order.total,
          paymentMethod: method,
          paymentStatus: paymentStatus,
        ),
      );
    } catch (e) {
      final error = AppException.from(e);
      if (error.isInsufficientStock) {
        _resetKeys();
        await _showOutOfStock(error);
      } else {
        SnackBarService.showSnackBar(error.message);
      }
    } finally {
      isPlacingOrder.value = false;
    }
  }

  /// Simulated online payment. The confirm call sets the order payment
  /// status on the backend (PAID, or FAILED when processing fails); any
  /// failure here leaves the order to be read back by [_readPaymentStatus].
  Future<void> _payOnline(String orderId, num amount) async {
    _paymentKey ??= generateIdempotencyKey();
    try {
      final intent = await PaymentService.createIntent(
        orderId: orderId,
        amount: amount,
        idempotencyKey: _paymentKey!,
      );
      await PaymentService.confirmIntent(intent.id);
    } catch (_) {
      // The order keeps its backend payment status (PENDING or FAILED).
    }
  }

  /// Re-reads the order so the success screen shows the real payment status.
  Future<String> _readPaymentStatus(
    String orderId, {
    required String fallback,
  }) async {
    try {
      final detail = await OrderService.getOrderDetail(orderId);
      if (detail.paymentStatus.isNotEmpty) return detail.paymentStatus;
    } catch (_) {
      // Use the checkout response below.
    }
    final value = fallback.trim().toUpperCase();
    return value.isEmpty ? 'PENDING' : value;
  }

  /// The backend removes the purchased lines from the cart after checkout,
  /// so the cart tab only needs a reload.
  Future<void> _refreshCart() async {
    if (Get.isRegistered<CartScreenController>()) {
      await Get.find<CartScreenController>().fetchCart();
    }
  }

  /// Lines of the out-of-stock dialog built from the 409 details
  /// (`{sku, requested, available}`); falls back to SKUs found in the
  /// message text for older backends.
  List<String> _outOfStockLines(AppException error) {
    final items = preview.value?.items ?? const <CheckoutPreviewItem>[];
    String nameOf(String sku) =>
        items.firstWhereOrNull((e) => e.sku == sku)?.name ?? sku;
    final shortages = error.stockShortages;
    if (shortages.isNotEmpty) {
      return [
        for (final s in shortages)
          tr('checkout.outOfStockLine', namedArgs: {
            'name': nameOf(s.sku),
            'available': '${s.available}',
            'requested': '${s.requested}',
          }),
      ];
    }
    final text = error.serverMessage ?? '';
    return items
        .where((e) => e.sku.isNotEmpty && text.contains(e.sku))
        .map((e) => e.name)
        .toList();
  }

  Future<void> _showOutOfStock(AppException error) async {
    final names = _outOfStockLines(error);
    await Get.dialog<void>(
      Builder(
        builder: (context) => AlertDialog(
          title: Text(tr('checkout.outOfStockTitle')),
          content: Text(
            names.isEmpty
                ? tr('checkout.outOfStockGeneric')
                : '${tr('checkout.outOfStockBody')}\n\n- ${names.join('\n- ')}',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text(tr('checkout.backToCart')),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
    if (Get.isRegistered<CartScreenController>()) {
      Get.find<CartScreenController>().fetchCart();
    }
    Get.back();
  }
}

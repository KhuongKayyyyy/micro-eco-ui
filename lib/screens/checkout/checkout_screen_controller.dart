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

  /// `PAID` when the simulated online payment went through, `PENDING`
  /// otherwise (COD or failed online payment).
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

  /// Cart rows that are checked out (ids are needed to clear them later).
  List<CartItemModel> _cartItems = const [];

  final addresses = <UserAddressModel>[].obs;
  final selectedAddressId = RxnString();
  final isLoadingAddresses = false.obs;
  final isSavingAddress = false.obs;

  final providers = <ShippingProviderModel>[].obs;
  final selectedProviderCode = RxnString();
  final feeEstimate = Rxn<ShippingFeeEstimate>();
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

  /// Fee of the chosen provider; the backend estimate is the same for every
  /// provider. Falls back to the preview fee while no estimate is loaded.
  num get shippingFee =>
      feeEstimate.value?.shippingFee ?? preview.value?.shippingFee ?? 0;

  num get subtotal => preview.value?.subtotal ?? 0;
  num get voucherDiscount => preview.value?.voucherDiscount ?? 0;

  num get total {
    final value = subtotal - voucherDiscount + shippingFee;
    return value < 0 ? 0 : value;
  }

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
      _cartItems = cart.selectedItems;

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
  /// fee estimate for its city/district.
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

  Future<void> _loadFee(UserAddressModel address) async {
    isLoadingFee.value = true;
    try {
      feeEstimate.value = await ShippingService.estimateFee(
        weight: preview.value?.totalQuantity,
        province: address.city,
        district: address.district,
      );
    } catch (_) {
      feeEstimate.value = null;
    } finally {
      isLoadingFee.value = false;
    }
  }

  void selectProvider(String code) {
    selectedProviderCode.value = code;
    providerError.value = null;
    _resetKeys();
  }

  void selectPaymentMethod(String method) {
    paymentMethod.value = method;
    _resetKeys();
  }

  void toggleItems() => itemsExpanded.toggle();

  /// Opens the address form; the entered address is saved on the backend,
  /// the list reloaded and the new address selected.
  Future<void> addAddress() async {
    final result = await Get.toNamed(AppRoutes.addAddress);
    if (result is! UserAddressModel) return;
    isSavingAddress.value = true;
    try {
      final saved = await AddressService.addMyAddress(
        UserAddressModel(
          id: '',
          recipientName: result.recipientName,
          phone: result.phone,
          line1: result.line1,
          ward: result.ward,
          district: result.district,
          city: result.city,
          isDefault: result.isDefault || addresses.isEmpty,
        ),
      );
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
        idempotencyKey: _checkoutKey!,
      );

      var paymentStatus = 'PENDING';
      if (method == PaymentMethodCode.online) {
        paymentStatus = await _payOnline(order.orderId, order.total);
      }

      await _clearPurchasedItems(previewValue);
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
      if (error.status == 409) {
        _resetKeys();
        await _showOutOfStock(error);
      } else {
        SnackBarService.showSnackBar(error.message);
      }
    } finally {
      isPlacingOrder.value = false;
    }
  }

  /// Simulated online payment. Any failure leaves the order pending.
  Future<String> _payOnline(String orderId, num amount) async {
    _paymentKey ??= generateIdempotencyKey();
    try {
      final intent = await PaymentService.createIntent(
        orderId: orderId,
        amount: amount,
        idempotencyKey: _paymentKey!,
      );
      final payment = await PaymentService.confirmIntent(intent.id);
      return payment.isSuccessful ? 'PAID' : 'PENDING';
    } catch (_) {
      return 'PENDING';
    }
  }

  /// The backend keeps purchased rows in the cart (decision Q4), so remove
  /// them here. Failures are ignored.
  Future<void> _clearPurchasedItems(CheckoutPreviewModel previewValue) async {
    final skus = previewValue.items.map((e) => e.sku).toSet();
    final ids = _cartItems
        .where((e) => skus.contains(e.sku))
        .map((e) => e.itemId)
        .toList();
    await Future.wait(
      ids.map((id) async {
        try {
          await CartService.removeItem(id);
        } catch (_) {
          // Ignored on purpose.
        }
      }),
    );
    if (Get.isRegistered<CartScreenController>()) {
      await Get.find<CartScreenController>().fetchCart();
    }
  }

  /// Names of the rows whose SKU appears in the 409 message, e.g.
  /// "Insufficient stock for SKUs: SKU1 (reason), SKU2 (reason)".
  List<String> _outOfStockNames(AppException error) {
    final text = [error.serverMessage ?? '', ...error.details].join(' ');
    final items = preview.value?.items ?? const <CheckoutPreviewItem>[];
    final matches = items
        .where((e) => e.sku.isNotEmpty && text.contains(e.sku))
        .map((e) => e.name)
        .toList();
    return matches;
  }

  Future<void> _showOutOfStock(AppException error) async {
    final names = _outOfStockNames(error);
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

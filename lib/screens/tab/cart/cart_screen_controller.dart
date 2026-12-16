import 'package:get/get.dart';
import 'package:ecommerce_app/data/service/cart_service.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';

class CartScreenController extends GetxController {
  final isLoading = true.obs;
  final carts = <CartModel>[].obs;
  final isCostExpanded = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCarts();
  }

  final _pendingAdds = <CartModel>[];

  Future<void> fetchCarts() async {
    isLoading.value = true;
    try {
      final result = await CartService.getCartItems();
      carts.assignAll(result);
    } finally {
      isLoading.value = false;
      // Re-apply items added while the initial load was still in flight.
      final pending = List<CartModel>.of(_pendingAdds);
      _pendingAdds.clear();
      for (final item in pending) {
        _mergeIntoCart(item);
      }
    }
  }

  void removeItem(String id) {
    carts.removeWhere((item) => item.id == id);
  }

  int get itemCount => carts.fold(0, (sum, item) => sum + item.quantity);

  /// Adds an item to the cart, merging the quantity when the id already exists.
  void addToCart({
    required String id,
    required String name,
    required String image,
    required double price,
    String description = '',
    int quantity = 1,
  }) {
    final newItem = CartModel(
      id: id,
      name: name,
      image: image,
      description: description,
      price: price,
      quantity: quantity,
    );
    if (isLoading.value) _pendingAdds.add(newItem);
    _mergeIntoCart(newItem);
  }

  void _mergeIntoCart(CartModel newItem) {
    final i = carts.indexWhere((item) => item.id == newItem.id);
    if (i >= 0) {
      final item = carts[i];
      carts[i] = CartModel(
        id: item.id,
        name: item.name,
        image: item.image,
        description: item.description,
        price: newItem.price,
        quantity: item.quantity + newItem.quantity,
      );
      return;
    }
    carts.add(newItem);
  }

  void increaseQty(String id) {
    final i = carts.indexWhere((item) => item.id == id);
    if (i < 0) return;
    final item = carts[i];
    carts[i] = CartModel(
      id: item.id,
      name: item.name,
      image: item.image,
      description: item.description,
      price: item.price,
      quantity: item.quantity + 1,
    );
  }

  void decreaseQty(String id) {
    final i = carts.indexWhere((item) => item.id == id);
    if (i < 0) return;
    final item = carts[i];
    if (item.quantity <= 1) return;
    carts[i] = CartModel(
      id: item.id,
      name: item.name,
      image: item.image,
      description: item.description,
      price: item.price,
      quantity: item.quantity - 1,
    );
  }

  double get subTotal =>
      carts.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  double get vat => 0.0;

  double get shippingFee => carts.isEmpty ? 0 : 80;

  double get total => subTotal + vat + shippingFee;

  void toggleCostExpanded() {
    isCostExpanded.toggle();
  }
}

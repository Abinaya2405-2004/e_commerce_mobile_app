import '../../../data/models/product.dart';
import '../../../data/models/shop_models.dart';

class ShopState {
  const ShopState({
    this.cart = const [],
    this.wishlistIds = const {},
    this.wishlistProducts = const [],
    this.addresses = const [],
    this.orders = const [],
    this.isLoadingAddresses = false,
    this.isLoadingOrders = false,
    this.isPlacingOrder = false,
    this.lastPlacedOrder,
    this.error,
  });

  final List<CartItem> cart;
  final Set<int> wishlistIds;
  final List<Product> wishlistProducts;
  final List<Address> addresses;
  final List<CustomerOrder> orders;
  final bool isLoadingAddresses;
  final bool isLoadingOrders;
  final bool isPlacingOrder;
  final CustomerOrder? lastPlacedOrder;
  final String? error;

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => cart.fold(0, (sum, item) => sum + item.total);
  double get discount =>
      subtotal >= 50 ? subtotal * ShopPricing.demoDiscountRate : 0;
  double get deliveryFee =>
      subtotal == 0 || subtotal >= ShopPricing.freeDeliveryMinimum
      ? 0
      : ShopPricing.standardDeliveryFee;
  double get total => subtotal - discount + deliveryFee;
}

class ShopInitial extends ShopState {
  const ShopInitial();
}

class ShopLoaded extends ShopState {
  const ShopLoaded({
    super.cart,
    super.wishlistIds,
    super.wishlistProducts,
    super.addresses,
    super.orders,
    super.isLoadingAddresses,
    super.isLoadingOrders,
    super.isPlacingOrder,
    super.lastPlacedOrder,
  });
}

class ShopFailure extends ShopState {
  const ShopFailure(
    String message, {
    super.cart,
    super.wishlistIds,
    super.wishlistProducts,
    super.addresses,
    super.orders,
    super.isLoadingAddresses,
    super.isLoadingOrders,
    super.isPlacingOrder,
    super.lastPlacedOrder,
  }) : super(error: message);
}

import '../datasources/hive_shop_local_data_source.dart';
import '../models/product.dart';
import '../models/shop_models.dart';

class ShopRepository {
  ShopRepository(this.localDataSource);

  final HiveShopLocalDataSource localDataSource;
  int? _userId;
  List<CartItem> cart = [];
  Set<int> wishlistIds = {};
  List<Product> _wishlistProducts = [];

  double calculateDiscount(double subtotal) =>
      subtotal >= 50 ? subtotal * ShopPricing.demoDiscountRate : 0;
  double calculateDeliveryFee(double subtotal) =>
      subtotal == 0 || subtotal >= ShopPricing.freeDeliveryMinimum
      ? 0
      : ShopPricing.standardDeliveryFee;
  double calculateTotal(double subtotal) =>
      subtotal - calculateDiscount(subtotal) + calculateDeliveryFee(subtotal);

  Future<void> loadSession(int? userId) async {
    _userId = userId;
    if (userId == null) {
      cart = [];
      wishlistIds = {};
      _wishlistProducts = [];
      return;
    }
    cart = localDataSource.cartFor(userId);
    wishlistIds = localDataSource.wishlistIdsFor(userId);
    _wishlistProducts = localDataSource.wishlistFor(userId);
  }

  Future<void> addToCart(Product product) async {
    final index = cart.indexWhere((item) => item.productId == product.id);
    final item = index >= 0
        ? cart[index].copyWithQuantity(cart[index].quantity + 1)
        : CartItem(
            productId: product.id,
            title: product.title,
            price: product.price,
            image: product.image,
            quantity: 1,
          );
    if (index >= 0) {
      cart[index] = item;
    } else {
      cart.add(item);
    }
    final userId = _userId;
    if (userId != null) {
      await localDataSource.putCartItem(userId, item);
    }
  }

  Future<void> setQuantity(int productId, int quantity) async {
    final index = cart.indexWhere((item) => item.productId == productId);
    if (index < 0) return;
    final userId = _userId;
    if (quantity <= 0) {
      cart.removeAt(index);
      if (userId != null) {
        await localDataSource.removeCartItem(userId, productId);
      }
      return;
    }
    final item = cart[index].copyWithQuantity(quantity);
    cart[index] = item;
    if (userId != null) {
      await localDataSource.putCartItem(userId, item);
    }
  }

  Future<void> toggleWishlist(Product product) async {
    final userId = _userId;
    if (userId == null) return;
    if (wishlistIds.remove(product.id)) {
      _wishlistProducts.removeWhere((p) => p.id == product.id);
      await localDataSource.removeWishlistProduct(userId, product.id);
    } else {
      wishlistIds.add(product.id);
      _wishlistProducts.add(product);
      await localDataSource.putWishlistProduct(userId, product);
    }
  }

  /// Returns the in-memory wishlist — no Hive read on every call.
  Future<List<Product>> wishlistProducts() async => _wishlistProducts;

  Future<List<Address>> addresses() async {
    final userId = _userId;
    return userId == null ? [] : localDataSource.addressesFor(userId);
  }

  Future<Address> addAddress(AddressInput input) async {
    final userId = _requireUser();
    return localDataSource.addAddress(userId, input);
  }

  Future<void> updateAddress(Address address) async {
    await localDataSource.updateAddress(_requireUser(), address);
  }

  Future<void> deleteAddress(int addressId) async {
    await localDataSource.deleteAddress(_requireUser(), addressId);
  }

  Future<CustomerOrder> placeOrder(
    Address address,
    String paymentMethod,
  ) async {
    final userId = _requireUser();
    if (cart.isEmpty) throw StateError('Your cart is empty');
    final subtotal = cart.fold<double>(0, (sum, item) => sum + item.total);
    final discount = calculateDiscount(subtotal);
    final deliveryFee = calculateDeliveryFee(subtotal);
    final now = DateTime.now();
    final order = CustomerOrder(
      id: now.microsecondsSinceEpoch,
      orderNumber: 'MW${now.millisecondsSinceEpoch}',
      total: subtotal - discount + deliveryFee,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      paymentMethod: paymentMethod,
      status: 'Order Placed',
      createdAt: now.toIso8601String(),
      items: cart
          .map(
            (item) => OrderItem(
              productId: item.productId,
              title: item.title,
              price: item.price,
              quantity: item.quantity,
            ),
          )
          .toList(),
      address: address,
    );
    await localDataSource.putOrder(userId, order);
    await localDataSource.clearCart(userId);
    cart = [];
    return order;
  }

  Future<List<CustomerOrder>> orders() async {
    final userId = _userId;
    return userId == null ? [] : localDataSource.ordersFor(userId);
  }

  int _requireUser() {
    final userId = _userId;
    if (userId == null) throw StateError('Please sign in to continue.');
    return userId;
  }
}

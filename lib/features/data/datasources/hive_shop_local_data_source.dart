import 'package:hive/hive.dart';

import '../models/product.dart';
import '../models/shop_models.dart';

class HiveShopLocalDataSource {
  HiveShopLocalDataSource({
    required this.cartBox,
    required this.wishlistBox,
    required this.addressBox,
    required this.orderBox,
  });

  final Box<CartItem> cartBox;
  final Box<Product> wishlistBox;
  final Box<Address> addressBox;
  final Box<CustomerOrder> orderBox;

  String _key(int userId, int id) => '$userId:$id';

  /// Returns all box values whose key starts with [userId:] without
  /// allocating a full Map copy (avoids the expensive [Box.toMap] call).
  Iterable<E> _valuesFor<E>(Box<E> box, int userId) {
    final prefix = '$userId:';
    return box.keys
        .where((key) => key.toString().startsWith(prefix))
        .map((key) => box.get(key)!);
  }

  List<CartItem> cartFor(int userId) => _valuesFor(cartBox, userId).toList();

  Future<void> putCartItem(int userId, CartItem item) =>
      cartBox.put(_key(userId, item.productId), item);

  Future<void> removeCartItem(int userId, int productId) =>
      cartBox.delete(_key(userId, productId));

  Future<void> clearCart(int userId) async {
    final keys = cartBox.keys
        .where((key) => key.toString().startsWith('$userId:'))
        .toList();
    await cartBox.deleteAll(keys);
  }

  Set<int> wishlistIdsFor(int userId) =>
      _valuesFor(wishlistBox, userId).map((p) => p.id).toSet();

  List<Product> wishlistFor(int userId) =>
      _valuesFor(wishlistBox, userId).toList();

  Future<void> putWishlistProduct(int userId, Product product) =>
      wishlistBox.put(_key(userId, product.id), product);

  Future<void> removeWishlistProduct(int userId, int productId) =>
      wishlistBox.delete(_key(userId, productId));

  List<Address> addressesFor(int userId) =>
      _valuesFor(addressBox, userId).toList();

  Future<Address> addAddress(int userId, AddressInput input) async {
    final address = Address(
      id: DateTime.now().microsecondsSinceEpoch,
      label: input.label,
      name: input.name,
      phone: input.phone,
      line1: input.line1,
      city: input.city,
      postalCode: input.postalCode,
      state: input.state,
    );
    await addressBox.put(_key(userId, address.id), address);
    return address;
  }

  Future<void> updateAddress(int userId, Address address) =>
      addressBox.put(_key(userId, address.id), address);

  Future<void> deleteAddress(int userId, int addressId) =>
      addressBox.delete(_key(userId, addressId));

  List<CustomerOrder> ordersFor(int userId) {
    final orders = _valuesFor(orderBox, userId).toList();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  Future<void> putOrder(int userId, CustomerOrder order) =>
      orderBox.put(_key(userId, order.id), order);
}

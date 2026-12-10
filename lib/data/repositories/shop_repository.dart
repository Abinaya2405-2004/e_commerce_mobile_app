import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/shop_models.dart';

class ShopRepository {
  ShopRepository(this.db);
  final Database db;
  int? _userId;
  final List<CartItem> cart = [];
  final Set<int> wishlistIds = {};

  static const double demoDiscountRate = 0.10;
  static const double freeDeliveryMinimum = 100;
  static const double standardDeliveryFee = 9.99;

  double calculateDiscount(double subtotal) =>
      subtotal >= 50 ? subtotal * demoDiscountRate : 0;
  double calculateDeliveryFee(double subtotal) =>
      subtotal == 0 || subtotal >= freeDeliveryMinimum
      ? 0
      : standardDeliveryFee;
  double calculateTotal(double subtotal) =>
      subtotal - calculateDiscount(subtotal) + calculateDeliveryFee(subtotal);

  Future<void> loadSession(int? userId) async {
    _userId = userId;
    cart.clear();
    wishlistIds.clear();
    if (userId == null) return;
    final cartRows = await db.query(
      'cart',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    cart.addAll(cartRows.map(CartItem.fromMap));
    final wishRows = await db.query(
      'wishlist',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    wishlistIds.addAll(wishRows.map((row) => row['product_id'] as int));
  }

  Future<void> addToCart(Product product) async {
    final index = cart.indexWhere((item) => item.productId == product.id);
    if (index >= 0) {
      await setQuantity(product.id, cart[index].quantity + 1);
      return;
    }
    final item = CartItem(
      productId: product.id,
      title: product.title,
      price: product.price,
      image: product.image,
      quantity: 1,
    );
    cart.add(item);
    if (_userId != null) {
      await db.insert('cart', {
        'user_id': _userId,
        'product_id': item.productId,
        'title': item.title,
        'price': item.price,
        'image': item.image,
        'quantity': item.quantity,
      });
    }
  }

  Future<void> setQuantity(int productId, int quantity) async {
    final index = cart.indexWhere((item) => item.productId == productId);
    if (index < 0) return;
    if (quantity <= 0) {
      cart.removeAt(index);
      await db.delete(
        'cart',
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [_userId, productId],
      );
    } else {
      cart[index] = cart[index].copyWithQuantity(quantity);
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [_userId, productId],
      );
    }
  }

  Future<void> toggleWishlist(Product product) async {
    if (_userId == null) return;
    if (wishlistIds.contains(product.id)) {
      wishlistIds.remove(product.id);
      await db.delete(
        'wishlist',
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [_userId, product.id],
      );
    } else {
      wishlistIds.add(product.id);
      await db.insert('wishlist', {
        'user_id': _userId,
        'product_id': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
      });
    }
  }

  Future<List<Product>> wishlistProducts() async {
    if (_userId == null) return [];
    final rows = await db.query(
      'wishlist',
      where: 'user_id = ?',
      whereArgs: [_userId],
    );
    return rows
        .map(
          (row) => Product(
            id: row['product_id'] as int,
            title: row['title'] as String,
            price: (row['price'] as num).toDouble(),
            description: '',
            category: '',
            image: row['image'] as String,
          ),
        )
        .toList();
  }

  Future<List<Address>> addresses() async {
    if (_userId == null) return [];
    final rows = await db.query(
      'addresses',
      where: 'user_id = ?',
      whereArgs: [_userId],
    );
    return rows.map(Address.fromMap).toList();
  }

  Future<void> addAddress(AddressInput input) async {
    await db.insert('addresses', {
      'user_id': _userId,
      'label': input.label,
      'name': input.name,
      'phone': input.phone,
      'line1': input.line1,
      'city': input.city,
      'postal_code': input.postalCode,
    });
  }

  Future<void> updateAddress(Address address) async {
    await db.update(
      'addresses',
      {
        'label': address.label,
        'name': address.name,
        'phone': address.phone,
        'line1': address.line1,
        'city': address.city,
        'postal_code': address.postalCode,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [address.id, _userId],
    );
  }

  Future<void> deleteAddress(int addressId) async {
    await db.delete(
      'addresses',
      where: 'id = ? AND user_id = ?',
      whereArgs: [addressId, _userId],
    );
  }

  Future<CustomerOrder> placeOrder(
    Address address,
    String paymentMethod,
  ) async {
    if (cart.isEmpty) throw Exception('Your cart is empty');
    final subtotal = cart.fold<double>(0, (sum, item) => sum + item.total);
    final discount = calculateDiscount(subtotal);
    final deliveryFee = calculateDeliveryFee(subtotal);
    final total = subtotal - discount + deliveryFee;
    final orderItems = cart
        .map(
          (item) => OrderItem(
            productId: item.productId,
            title: item.title,
            price: item.price,
            quantity: item.quantity,
          ),
        )
        .toList();
    final now = DateTime.now();
    final orderNumber = 'MW${now.millisecondsSinceEpoch}';
    final id = await db.insert('orders', {
      'user_id': _userId,
      'order_number': orderNumber,
      'total': total,
      'subtotal': subtotal,
      'discount': discount,
      'delivery_fee': deliveryFee,
      'payment_method': paymentMethod,
      'status': 'Order Placed',
      'created_at': now.toIso8601String(),
      'items_json': jsonEncode(
        cart
            .map(
              (item) => {
                'productId': item.productId,
                'title': item.title,
                'price': item.price,
                'quantity': item.quantity,
              },
            )
            .toList(),
      ),
      'address_json': jsonEncode(address.toJson()),
    });
    await db.transaction((txn) async {
      for (final item in cart) {
        await txn.insert('order_items', {
          'order_id': id,
          'product_id': item.productId,
          'title': item.title,
          'price': item.price,
          'quantity': item.quantity,
        });
      }
    });
    await db.delete('cart', where: 'user_id = ?', whereArgs: [_userId]);
    cart.clear();
    return CustomerOrder(
      id: id,
      orderNumber: orderNumber,
      total: total,
      subtotal: subtotal,
      discount: discount,
      deliveryFee: deliveryFee,
      paymentMethod: paymentMethod,
      status: 'Order Placed',
      createdAt: now.toIso8601String(),
      items: orderItems,
      address: address,
    );
  }

  Future<List<CustomerOrder>> orders() async {
    if (_userId == null) return [];
    final rows = await db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [_userId],
      orderBy: 'id DESC',
    );
    final result = <CustomerOrder>[];
    for (final row in rows) {
      final orderId = row['id'] as int;
      final itemRows = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );
      final addressMap =
          jsonDecode(row['address_json'] as String) as Map<String, dynamic>;
      final address = Address(
        id: addressMap['id'] as int,
        label: addressMap['label'] as String,
        name: addressMap['name'] as String,
        phone: addressMap['phone'] as String,
        line1: addressMap['line1'] as String,
        city: addressMap['city'] as String,
        postalCode: addressMap['postalCode'] as String,
      );
      result.add(
        CustomerOrder(
          id: orderId,
          orderNumber: row['order_number'] as String,
          total: (row['total'] as num).toDouble(),
          subtotal:
              (row['subtotal'] as num?)?.toDouble() ??
              (row['total'] as num).toDouble(),
          discount: (row['discount'] as num?)?.toDouble() ?? 0,
          deliveryFee: (row['delivery_fee'] as num?)?.toDouble() ?? 0,
          paymentMethod: row['payment_method'] as String? ?? 'Cash on Delivery',
          status: row['status'] as String,
          createdAt: row['created_at'] as String,
          items: itemRows
              .map(
                (item) => OrderItem(
                  productId: item['product_id'] as int,
                  title: item['title'] as String,
                  price: (item['price'] as num).toDouble(),
                  quantity: item['quantity'] as int,
                ),
              )
              .toList(),
          address: address,
        ),
      );
    }
    return result;
  }
}

class AddressInput {
  const AddressInput({
    required this.label,
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.postalCode,
  });
  final String label;
  final String name;
  final String phone;
  final String line1;
  final String city;
  final String postalCode;
}

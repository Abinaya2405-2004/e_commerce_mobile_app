class CartItem {
  const CartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });

  final int productId;
  final String title;
  final double price;
  final String image;
  final int quantity;
  double get total => price * quantity;

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
    productId: map['product_id'] as int,
    title: map['title'] as String,
    price: (map['price'] as num).toDouble(),
    image: map['image'] as String,
    quantity: map['quantity'] as int,
  );

  CartItem copyWithQuantity(int quantity) => CartItem(
    productId: productId,
    title: title,
    price: price,
    image: image,
    quantity: quantity,
  );
}

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.postalCode,
    this.state = '',
  });

  final int id;
  final String label;
  final String name;
  final String phone;
  final String line1;
  final String city;
  final String postalCode;
  final String state;

  String get cityStatePostalCode => [
    city,
    if (state.trim().isNotEmpty) state,
    postalCode,
  ].join(', ');

  factory Address.fromMap(Map<String, dynamic> map) => Address(
    id: map['id'] as int,
    label: map['label'] as String,
    name: map['name'] as String,
    phone: map['phone'] as String,
    line1: map['line1'] as String,
    city: map['city'] as String,
    postalCode: map['postal_code'] as String,
    state: map['state'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'name': name,
    'phone': phone,
    'line1': line1,
    'city': city,
    'state': state,
    'postalCode': postalCode,
  };
}

class AddressInput {
  const AddressInput({
    required this.label,
    required this.name,
    required this.phone,
    required this.line1,
    required this.city,
    required this.postalCode,
    this.state = '',
  });

  final String label;
  final String name;
  final String phone;
  final String line1;
  final String city;
  final String postalCode;
  final String state;
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.orderNumber,
    required this.total,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.items = const [],
    this.address,
  });

  final int id;
  final String orderNumber;
  final double total;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final String paymentMethod;
  final String status;
  final String createdAt;
  final List<OrderItem> items;
  final Address? address;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
  });
  final int productId;
  final String title;
  final double price;
  final int quantity;
  double get total => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as int,
    title: json['title'] as String,
    price: (json['price'] as num).toDouble(),
    quantity: json['quantity'] as int,
  );
}

abstract final class ShopPricing {
  static const double demoDiscountRate = 0.10;
  static const double freeDeliveryMinimum = 100;
  static const double standardDeliveryFee = 9.99;
}

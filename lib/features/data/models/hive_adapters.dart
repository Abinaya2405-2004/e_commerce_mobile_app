import 'package:hive/hive.dart';

import 'product.dart';
import 'shop_models.dart';

class ProductAdapter extends TypeAdapter<Product> {
  @override
  int get typeId => 1;

  @override
  Product read(BinaryReader reader) {
    final fields = _readFields(reader);
    return Product(
      id: _readInt(fields, 0),
      title: _readString(fields, 1),
      price: _readNumber(fields, 2),
      description: _readString(fields, 3),
      category: _readString(fields, 4),
      image: _readString(fields, 5),
      rating: _readNumber(fields, 6),
      ratingCount: _readInt(fields, 7),
    );
  }

  @override
  void write(BinaryWriter writer, Product value) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(value.id)
      ..writeByte(1)
      ..write(value.title)
      ..writeByte(2)
      ..write(value.price)
      ..writeByte(3)
      ..write(value.description)
      ..writeByte(4)
      ..write(value.category)
      ..writeByte(5)
      ..write(value.image)
      ..writeByte(6)
      ..write(value.rating)
      ..writeByte(7)
      ..write(value.ratingCount);
  }
}

class CartItemAdapter extends TypeAdapter<CartItem> {
  @override
  int get typeId => 2;

  @override
  CartItem read(BinaryReader reader) {
    final fields = _readFields(reader);
    return CartItem(
      productId: _readInt(fields, 0),
      title: _readString(fields, 1),
      price: _readNumber(fields, 2),
      image: _readString(fields, 3),
      quantity: _readInt(fields, 4),
    );
  }

  @override
  void write(BinaryWriter writer, CartItem value) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(value.productId)
      ..writeByte(1)
      ..write(value.title)
      ..writeByte(2)
      ..write(value.price)
      ..writeByte(3)
      ..write(value.image)
      ..writeByte(4)
      ..write(value.quantity);
  }
}

class AddressAdapter extends TypeAdapter<Address> {
  @override
  int get typeId => 3;

  @override
  Address read(BinaryReader reader) {
    final fields = _readFields(reader);
    return Address(
      id: _readInt(fields, 0),
      label: _readString(fields, 1),
      name: _readString(fields, 2),
      phone: _readString(fields, 3),
      line1: _readString(fields, 4),
      city: _readString(fields, 5),
      postalCode: _readString(fields, 6),
      state: fields[7] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, Address value) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(value.id)
      ..writeByte(1)
      ..write(value.label)
      ..writeByte(2)
      ..write(value.name)
      ..writeByte(3)
      ..write(value.phone)
      ..writeByte(4)
      ..write(value.line1)
      ..writeByte(5)
      ..write(value.city)
      ..writeByte(6)
      ..write(value.postalCode)
      ..writeByte(7)
      ..write(value.state);
  }
}

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  int get typeId => 4;

  @override
  OrderItem read(BinaryReader reader) {
    final fields = _readFields(reader);
    return OrderItem(
      productId: _readInt(fields, 0),
      title: _readString(fields, 1),
      price: _readNumber(fields, 2),
      quantity: _readInt(fields, 3),
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem value) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(value.productId)
      ..writeByte(1)
      ..write(value.title)
      ..writeByte(2)
      ..write(value.price)
      ..writeByte(3)
      ..write(value.quantity);
  }
}

class CustomerOrderAdapter extends TypeAdapter<CustomerOrder> {
  @override
  int get typeId => 5;

  @override
  CustomerOrder read(BinaryReader reader) {
    final fields = _readFields(reader);
    final items = fields[9];
    return CustomerOrder(
      id: _readInt(fields, 0),
      orderNumber: _readString(fields, 1),
      total: _readNumber(fields, 2),
      subtotal: _readNumber(fields, 3),
      discount: _readNumber(fields, 4),
      deliveryFee: _readNumber(fields, 5),
      paymentMethod: _readString(fields, 6),
      status: _readString(fields, 7),
      createdAt: _readString(fields, 8),
      items: items == null ? const [] : (items as List).cast<OrderItem>(),
      address: fields[10] as Address?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerOrder value) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(value.id)
      ..writeByte(1)
      ..write(value.orderNumber)
      ..writeByte(2)
      ..write(value.total)
      ..writeByte(3)
      ..write(value.subtotal)
      ..writeByte(4)
      ..write(value.discount)
      ..writeByte(5)
      ..write(value.deliveryFee)
      ..writeByte(6)
      ..write(value.paymentMethod)
      ..writeByte(7)
      ..write(value.status)
      ..writeByte(8)
      ..write(value.createdAt)
      ..writeByte(9)
      ..write(value.items)
      ..writeByte(10)
      ..write(value.address);
  }
}

Map<int, dynamic> _readFields(BinaryReader reader) {
  final fields = <int, dynamic>{};
  for (var index = 0; index < reader.readByte(); index++) {
    fields[reader.readByte()] = reader.read();
  }
  return fields;
}

String _readString(Map<int, dynamic> fields, int fieldId) =>
    fields[fieldId] as String? ?? '';

double _readNumber(Map<int, dynamic> fields, int fieldId) =>
    (fields[fieldId] as num?)?.toDouble() ?? 0;

int _readInt(Map<int, dynamic> fields, int fieldId) =>
    (fields[fieldId] as num?)?.toInt() ?? 0;

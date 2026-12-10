import 'dart:io';
import 'dart:isolate';

import 'package:e_commerce/core/services/local_database.dart';
import 'package:e_commerce/features/data/models/hive_adapters.dart';
import 'package:e_commerce/features/data/models/product.dart';
import 'package:e_commerce/features/data/models/shop_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

const _incompatibleCatalogBoxName = 'catalog_v5';
const _incompatibleCatalogTypeId = 32;

void main() {
  test(
    'recovers from an unknown cached type without deleting user data',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'oliva-hive-recovery-',
      );
      final messages = ReceivePort();

      try {
        await Isolate.spawn(_writeLegacyCatalog, [
          directory.path,
          messages.sendPort,
        ]);
        expect(await messages.first, 'ready');

        Hive.init(directory.path);
        LocalDatabase.registerAdapters();
        await LocalDatabase.openBoxes();

        expect(LocalDatabase.instance.catalog.isEmpty, isTrue);
        final savedUser = LocalDatabase.instance.users.get('keep') as Map;
        expect(savedUser['name'], 'Saved User');
        final legacyOrder = LocalDatabase.instance.orders.get('1:5');
        expect(legacyOrder?.id, 5);
        expect(legacyOrder?.items, isEmpty);

        const savedProduct = Product(
          id: 9,
          title: 'Saved product',
          price: 12,
          description: 'Description',
          category: 'Accessories',
          image: 'image.png',
        );
        await LocalDatabase.instance.wishlist.put('1:9', savedProduct);
        expect(
          LocalDatabase.instance.wishlist.get('1:9')?.title,
          savedProduct.title,
        );
        await LocalDatabase.instance.catalog.put('products', [savedProduct]);
        expect(
          LocalDatabase.instance.catalog
              .get('products')!
              .cast<Product>()
              .single
              .title,
          savedProduct.title,
        );

        const cartItem = CartItem(
          productId: 9,
          title: 'Saved product',
          price: 12,
          image: 'image.png',
          quantity: 2,
        );
        await LocalDatabase.instance.cart.put('1:9', cartItem);
        expect(LocalDatabase.instance.cart.get('1:9')?.quantity, 2);

        const address = Address(
          id: 1,
          label: 'Home',
          name: 'Saved User',
          phone: '123',
          line1: '1 Main St',
          city: 'Town',
          postalCode: '00000',
        );
        await LocalDatabase.instance.addresses.put('1:1', address);
        expect(
          LocalDatabase.instance.addresses.get('1:1')?.line1,
          address.line1,
        );

        const order = CustomerOrder(
          id: 2,
          orderNumber: 'MW2',
          total: 12,
          subtotal: 12,
          discount: 0,
          deliveryFee: 0,
          paymentMethod: 'Card',
          status: 'Placed',
          createdAt: '2026-12-10',
          items: [
            OrderItem(
              productId: 9,
              title: 'Saved product',
              price: 12,
              quantity: 1,
            ),
          ],
          address: address,
        );
        await LocalDatabase.instance.orders.put('1:2', order);
        expect(
          LocalDatabase.instance.orders.get('1:2')?.items.single.title,
          'Saved product',
        );

        final savedAt = DateTime.utc(2026, 12, 10);
        await LocalDatabase.instance.cacheTimes.put('products', savedAt);
        expect(LocalDatabase.instance.cacheTimes.get('products'), savedAt);
      } finally {
        await Hive.close();
        messages.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

Future<void> _writeLegacyCatalog(List<Object> arguments) async {
  final path = arguments[0] as String;
  final sendPort = arguments[1] as SendPort;

  try {
    Hive.init(path);
    Hive.registerAdapter(_LegacyCacheEntryAdapter());
    Hive.registerAdapter(_LegacyCustomerOrderAdapter());
    await Hive.openBox<Map>(
      'users',
    ).then((box) => box.put('keep', {'name': 'Saved User'}));
    final catalog = await Hive.openBox<List>(_incompatibleCatalogBoxName);
    await catalog.put('products', [_LegacyCacheEntry()]);
    final orders = await Hive.openBox<CustomerOrder>('orders_v2');
    await orders.put(
      '1:5',
      const CustomerOrder(
        id: 5,
        orderNumber: 'MW5',
        total: 10,
        subtotal: 10,
        discount: 0,
        deliveryFee: 0,
        paymentMethod: 'Cash',
        status: 'Placed',
        createdAt: '2026-12-10',
      ),
    );
    await Hive.close();
    sendPort.send('ready');
  } catch (error) {
    sendPort.send(error.toString());
  }
}

class _LegacyCacheEntry {
  const _LegacyCacheEntry();
}

class _LegacyCacheEntryAdapter extends TypeAdapter<_LegacyCacheEntry> {
  @override
  int get typeId => _incompatibleCatalogTypeId;

  @override
  _LegacyCacheEntry read(BinaryReader reader) {
    reader.readString();
    return const _LegacyCacheEntry();
  }

  @override
  void write(BinaryWriter writer, _LegacyCacheEntry value) {
    writer.writeString('legacy');
  }
}

class _LegacyCustomerOrderAdapter extends TypeAdapter<CustomerOrder> {
  @override
  int get typeId => 5;

  @override
  CustomerOrder read(BinaryReader reader) =>
      CustomerOrderAdapter().read(reader);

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
      ..write(null)
      ..writeByte(10)
      ..write(value.address);
  }
}

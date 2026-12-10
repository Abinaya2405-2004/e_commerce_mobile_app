import '../../../data/models/product.dart';
import '../../../data/models/shop_models.dart';

abstract class ShopEvent {
  const ShopEvent();
}

class ShopSessionChanged extends ShopEvent {
  const ShopSessionChanged(this.userId);

  final int? userId;
}

class CartItemAdded extends ShopEvent {
  const CartItemAdded(this.product);

  final Product product;
}

class CartQuantityChanged extends ShopEvent {
  const CartQuantityChanged({required this.productId, required this.quantity});

  final int productId;
  final int quantity;
}

class WishlistToggled extends ShopEvent {
  const WishlistToggled(this.product);

  final Product product;
}

class AddressesRequested extends ShopEvent {
  const AddressesRequested();
}

class AddressAdded extends ShopEvent {
  const AddressAdded(this.address);

  final AddressInput address;
}

class AddressUpdated extends ShopEvent {
  const AddressUpdated(this.address);

  final Address address;
}

class AddressDeleted extends ShopEvent {
  const AddressDeleted(this.addressId);

  final int addressId;
}

class OrdersRequested extends ShopEvent {
  const OrdersRequested();
}

class OrderSubmitted extends ShopEvent {
  const OrderSubmitted({required this.address, required this.paymentMethod});

  final Address address;
  final String paymentMethod;
}

class OrderSuccessAcknowledged extends ShopEvent {
  const OrderSuccessAcknowledged();
}

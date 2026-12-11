import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../../data/models/shop_models.dart';
import '../../../data/repositories/shop_repository.dart';
import 'shop_event.dart';
import 'shop_state.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  ShopBloc(this.repository) : super(const ShopInitial()) {
    on<ShopSessionChanged>(_sessionChanged);
    on<CartItemAdded>(_cartItemAdded);
    on<CartQuantityChanged>(_cartQuantityChanged);
    on<WishlistToggled>(_wishlistToggled);
    on<AddressesRequested>(_addressesRequested);
    on<AddressAdded>(_addressAdded);
    on<AddressUpdated>(_addressUpdated);
    on<AddressDeleted>(_addressDeleted);
    on<OrdersRequested>(_ordersRequested);
    on<OrderSubmitted>(_orderSubmitted);
    on<OrderSuccessAcknowledged>(_orderSuccessAcknowledged);
  }

  final ShopRepository repository;
  List<Address> _addresses = [];
  List<CustomerOrder> _orders = [];
  bool _isSubmittingOrder = false;

  Future<void> _sessionChanged(
    ShopSessionChanged event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.loadSession(event.userId);
      _addresses = await repository.addresses();
      _orders = await repository.orders();
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not load saved shopping data: $error'));
    }
  }

  Future<void> _cartItemAdded(
    CartItemAdded event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.addToCart(event.product);
      emit(await _snapshot());
    } on HiveError catch (error) {
      emit(_failure('Could not add this item to your bag: $error'));
    } on Exception catch (error) {
      emit(_failure('Could not add this item to your bag: $error'));
    }
  }

  Future<void> _cartQuantityChanged(
    CartQuantityChanged event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.setQuantity(event.productId, event.quantity);
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not update the item quantity: $error'));
    }
  }

  Future<void> _wishlistToggled(
    WishlistToggled event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.toggleWishlist(event.product);
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not update your favorites: $error'));
    }
  }

  Future<void> _addressesRequested(
    AddressesRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(await _snapshot(isLoadingAddresses: true));
    try {
      _addresses = await repository.addresses();
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not load saved addresses: $error'));
    }
  }

  Future<void> _addressAdded(
    AddressAdded event,
    Emitter<ShopState> emit,
  ) async {
    try {
      final address = await repository.addAddress(event.address);
      _addresses = [..._addresses, address];
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not save this address: $error'));
    }
  }

  Future<void> _addressUpdated(
    AddressUpdated event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.updateAddress(event.address);
      _addresses = [
        for (final address in _addresses)
          if (address.id == event.address.id) event.address else address,
      ];
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not update this address: $error'));
    }
  }

  Future<void> _addressDeleted(
    AddressDeleted event,
    Emitter<ShopState> emit,
  ) async {
    try {
      await repository.deleteAddress(event.addressId);
      _addresses = _addresses
          .where((address) => address.id != event.addressId)
          .toList();
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not delete this address: $error'));
    }
  }

  Future<void> _ordersRequested(
    OrdersRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(await _snapshot(isLoadingOrders: true));
    try {
      _orders = await repository.orders();
      emit(await _snapshot());
    } on Exception catch (error) {
      emit(_failure('Could not load your orders: $error'));
    }
  }

  Future<void> _orderSubmitted(
    OrderSubmitted event,
    Emitter<ShopState> emit,
  ) async {
    if (_isSubmittingOrder) return;
    _isSubmittingOrder = true;
    try {
      emit(await _snapshot(isPlacingOrder: true));
      final order = await repository.placeOrder(
        event.address,
        event.paymentMethod,
      );
      _orders = [
        order,
        ..._orders.where((existing) => existing.id != order.id),
      ];
      emit(await _snapshot(lastPlacedOrder: order));
    } on Exception catch (error) {
      emit(_failure('Order could not be saved: $error'));
    } on StateError catch (error) {
      emit(_failure('Order could not be saved: $error'));
    } finally {
      _isSubmittingOrder = false;
    }
  }

  Future<void> _orderSuccessAcknowledged(
    OrderSuccessAcknowledged event,
    Emitter<ShopState> emit,
  ) async {
    emit(await _snapshot(clearLastOrder: true));
  }

  Future<ShopLoaded> _snapshot({
    bool isLoadingAddresses = false,
    bool isLoadingOrders = false,
    bool isPlacingOrder = false,
    CustomerOrder? lastPlacedOrder,
    bool clearLastOrder = false,
  }) async => ShopLoaded(
    cart: List.unmodifiable(repository.cart),
    wishlistIds: Set.unmodifiable(repository.wishlistIds),
    wishlistProducts: List.unmodifiable(await repository.wishlistProducts()),
    addresses: List.unmodifiable(_addresses),
    orders: List.unmodifiable(_orders),
    isLoadingAddresses: isLoadingAddresses,
    isLoadingOrders: isLoadingOrders,
    isPlacingOrder: isPlacingOrder,
    lastPlacedOrder: clearLastOrder
        ? null
        : lastPlacedOrder ?? state.lastPlacedOrder,
  );

  ShopFailure _failure(String message) => ShopFailure(
    message,
    cart: state.cart,
    wishlistIds: state.wishlistIds,
    wishlistProducts: state.wishlistProducts,
    addresses: _addresses,
    orders: _orders,
  );
}

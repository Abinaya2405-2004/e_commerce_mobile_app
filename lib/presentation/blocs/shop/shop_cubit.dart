import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/models/shop_models.dart';
import '../../../data/repositories/shop_repository.dart';

class ShopState {
  const ShopState({this.cart = const [], this.wishlistIds = const {}});
  final List<CartItem> cart;
  final Set<int> wishlistIds;
  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => cart.fold(0, (sum, item) => sum + item.total);
  double get discount =>
      subtotal >= 50 ? subtotal * ShopRepository.demoDiscountRate : 0;
  double get deliveryFee =>
      subtotal == 0 || subtotal >= ShopRepository.freeDeliveryMinimum
      ? 0
      : ShopRepository.standardDeliveryFee;
  double get total => subtotal - discount + deliveryFee;
}

class ShopCubit extends Cubit<ShopState> {
  ShopCubit(this.repository) : super(const ShopState()) {
    refresh();
  }
  final ShopRepository repository;

  void refresh() {
    emit(
      ShopState(
        cart: List.of(repository.cart),
        wishlistIds: Set.of(repository.wishlistIds),
      ),
    );
  }

  Future<void> addToCart(Product product) async {
    await repository.addToCart(product);
    refresh();
  }

  Future<void> setQuantity(int productId, int quantity) async {
    await repository.setQuantity(productId, quantity);
    refresh();
  }

  Future<void> toggleWishlist(Product product) async {
    await repository.toggleWishlist(product);
    refresh();
  }
}

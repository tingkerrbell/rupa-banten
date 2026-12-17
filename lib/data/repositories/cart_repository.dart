
import '../models/cart_model.dart';

abstract class CartRepository {
  Future<CartModel?> getCart(String buyerId);

  Future<void> addItem({
    required String buyerId,
    required CartItemModel item,
  });

  Future<void> updateItemQuantity({
    required String buyerId,
    required String productId,
    required int quantity,
  });

  Future<void> removeItem({
    required String buyerId,
    required String productId,
  });

  Future<void> clearCart(String buyerId);

  Future<void> saveCart(CartModel cart);
}

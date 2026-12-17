
import '../../models/cart_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../cart_repository.dart';

class FirestoreCartRepository implements CartRepository {
  final FirestoreProvider _provider;

  FirestoreCartRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  static const String _collection = 'carts';

  @override
  Future<CartModel?> getCart(String buyerId) async {
    final snapshot = await _provider
        .document('$_collection/$buyerId')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return CartModel.fromJson({
      ...snapshot.data()!,
      'id': snapshot.id,
    });
  }

  @override
  Future<void> addItem({
    required String buyerId,
    required CartItemModel item,
  }) async {
    final cart = await getCart(buyerId);
    final items = cart?.items.toList() ?? [];

    final index = items.indexWhere(
      (existing) => existing.productId == item.productId,
    );

    if (index != -1) {
      final existing = items[index];

      items[index] = CartItemModel(
        productId: existing.productId,
        storeId: existing.storeId,
        quantity: existing.quantity + item.quantity,
        selected: existing.selected,
      );
    } else {
      items.add(item);
    }

    await saveCart(
      CartModel(
        id: buyerId,
        buyerId: buyerId,
        items: items,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> updateItemQuantity({
    required String buyerId,
    required String productId,
    required int quantity,
  }) async {
    final cart = await getCart(buyerId);
    if (cart == null) return;

    final items = cart.items.map((item) {
      if (item.productId != productId) return item;

      return CartItemModel(
        productId: item.productId,
        storeId: item.storeId,
        quantity: quantity,
        selected: item.selected,
      );
    }).toList();

    await saveCart(
      CartModel(
        id: buyerId,
        buyerId: buyerId,
        items: items,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> removeItem({
    required String buyerId,
    required String productId,
  }) async {
    final cart = await getCart(buyerId);
    if (cart == null) return;

    final items = cart.items
        .where((item) => item.productId != productId)
        .toList();

    await saveCart(
      CartModel(
        id: buyerId,
        buyerId: buyerId,
        items: items,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> clearCart(String buyerId) async {
    await saveCart(
      CartModel(
        id: buyerId,
        buyerId: buyerId,
        items: [],
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> saveCart(CartModel cart) async {
    final updatedCart = CartModel(
      id: cart.buyerId,
      buyerId: cart.buyerId,
      items: cart.items,
      updatedAt: DateTime.now(),
    );

    await _provider
        .document('$_collection/${cart.buyerId}')
        .set(updatedCart.toJson());
  }
}

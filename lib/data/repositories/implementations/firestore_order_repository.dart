
import '../../models/order_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../order_repository.dart';

class FirestoreOrderRepository implements OrderRepository {
  final FirestoreProvider _provider;

  FirestoreOrderRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  static const String _collection = 'orders';

  @override
  Future<List<OrderModel>> getOrdersByBuyer(String buyerId) async {
    final snapshot = await _provider
        .collection(_collection)
        .where('buyerId', isEqualTo: buyerId)
        .get();

    return snapshot.docs.map((doc) {
      return OrderModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<List<OrderModel>> getOrdersBySeller(String sellerId) async {
    final snapshot = await _provider
        .collection(_collection)
        .where('sellerId', isEqualTo: sellerId)
        .get();

    return snapshot.docs.map((doc) {
      return OrderModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<OrderModel?> getOrderById(String orderId) async {
    final snapshot = await _provider
        .document('$_collection/$orderId')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return OrderModel.fromJson({
      ...snapshot.data()!,
      'id': snapshot.id,
    });
  }

  @override
  Future<void> createOrder(OrderModel order) async {
    await _provider
        .document('$_collection/${order.id}')
        .set(order.toJson());
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    await _provider
        .document('$_collection/$orderId')
        .update({
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(
      orderId: orderId,
      status: 'cancelled',
    );
  }
}

import '../../models/order_model.dart';
import '../../providers/local/sqlite_provider.dart';
import '../../providers/remote/firestore_provider.dart';
import '../order_repository.dart';

class FirestoreOrderRepository implements OrderRepository {
  final FirestoreProvider _provider;
  final SQLiteProvider _sqliteProvider;

  FirestoreOrderRepository({
    FirestoreProvider? provider,
    SQLiteProvider? sqliteProvider,
  }) : _provider = provider ?? FirestoreProvider(),
       _sqliteProvider = sqliteProvider ?? SQLiteProvider();

  static const String _collection = 'orders';

  // =========================
  // CACHE HELPERS
  // =========================

  Future<void> _refreshCachedOrder(String orderId) async {
    try {
      final snapshot = await _provider.document('$_collection/$orderId').get();

      if (!snapshot.exists || snapshot.data() == null) return;

      final order = OrderModel.fromJson({
        ...snapshot.data()!,
        'id': snapshot.id,
      });

      await _sqliteProvider.cacheOrders([order]);
    } catch (_) {
      // Cache tetap menggunakan data terakhir jika refresh gagal.
    }
  }

  // =========================
  // GET ORDERS
  // =========================

  @override
  Future<List<OrderModel>> getOrdersByBuyer(String buyerId) async {
    try {
      final snapshot = await _provider
          .collection(_collection)
          .where('buyerId', isEqualTo: buyerId)
          .get();

      final orders = snapshot.docs.map((doc) {
        return OrderModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      await _sqliteProvider.cacheOrders(orders);

      return orders;
    } catch (_) {
      return _sqliteProvider.getCachedOrders(buyerId: buyerId);
    }
  }

  @override
  Future<List<OrderModel>> getOrdersBySeller(String sellerId) async {
    try {
      final snapshot = await _provider
          .collection(_collection)
          .where('sellerId', isEqualTo: sellerId)
          .get();

      final orders = snapshot.docs.map((doc) {
        return OrderModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      await _sqliteProvider.cacheOrders(orders);

      return orders;
    } catch (_) {
      return _sqliteProvider.getCachedOrders(sellerId: sellerId);
    }
  }

  @override
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final snapshot = await _provider.document('$_collection/$orderId').get();

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      final order = OrderModel.fromJson({
        ...snapshot.data()!,
        'id': snapshot.id,
      });

      await _sqliteProvider.cacheOrders([order]);

      return order;
    } catch (_) {
      return _sqliteProvider.getCachedOrderById(orderId);
    }
  }

  // =========================
  // CREATE ORDER
  // =========================

  @override
  Future<void> createOrder(OrderModel order) async {
    await _provider.document('$_collection/${order.id}').set(order.toJson());

    await _sqliteProvider.cacheOrders([order]);
  }

  // =========================
  // UPDATE ORDER
  // =========================

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    await _provider.document('$_collection/$orderId').update({
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    await _refreshCachedOrder(orderId);
  }

  @override
  Future<void> requestCancellation({
    required String orderId,
    required String reason,
  }) async {
    final now = DateTime.now().toIso8601String();

    await _provider.document('$_collection/$orderId').update({
      'cancellationStatus': 'requested',
      'cancellationReason': reason,
      'cancellationRequestedAt': now,
      'updatedAt': now,
    });

    await _refreshCachedOrder(orderId);
  }

  @override
  Future<void> respondToCancellation({
    required String orderId,
    required bool approved,
  }) async {
    final now = DateTime.now().toIso8601String();

    await _provider.document('$_collection/$orderId').update({
      'cancellationStatus': approved ? 'approved' : 'rejected',
      'cancellationRespondedAt': now,
      'updatedAt': now,
      if (approved) 'status': 'cancelled',
    });

    await _refreshCachedOrder(orderId);
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId: orderId, status: 'cancelled');
  }
}

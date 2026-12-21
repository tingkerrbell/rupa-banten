
import '../models/order_model.dart';

abstract class OrderRepository {
  Future<List<OrderModel>> getOrdersByBuyer(String buyerId);

  Future<List<OrderModel>> getOrdersBySeller(String sellerId);

  Future<OrderModel?> getOrderById(String orderId);

  Future<void> createOrder(OrderModel order);

  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  });

  Future<void> requestCancellation({
    required String orderId,
    required String reason,
  });

  Future<void> respondToCancellation({
    required String orderId,
    required bool approved,
  });

  Future<void> cancelOrder(String orderId);
}

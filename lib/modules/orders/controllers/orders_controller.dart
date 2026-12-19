import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../presentation/controller/auth_controller.dart';

class OrdersController extends GetxController {
  final _repo = Get.find<OrderRepository>();
  final _auth = Get.find<AuthController>();

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.getOrdersByBuyer(_auth.currentUser.value!.uid);
      // Terbaru di atas
      result.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      orders.assignAll(result);
    } catch (e, st) {
      debugPrint('ORDERS ERROR: $e\n$st');
      error.value = 'Gagal memuat pesanan.';  
    }
    isLoading.value = false;
  }
}
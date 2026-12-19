import 'package:get/get.dart';

import '../../presentation/controller/seller_dashboard_controller.dart';

/// Binding untuk rute [AppRoutes.sellerDashboard].
///
/// Hanya mendaftarkan controller milik halaman ini. Dependency lintas fitur
/// (StoreRepository, ProductRepository, OrderRepository, AuthController)
/// sudah didaftarkan oleh InitialBinding dan hanya diambil lewat Get.find
/// di dalam controller.
class SellerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    // Tanpa fenix dan tanpa permanent: controller dibuat saat pertama kali
    // dibutuhkan dan dibuang bersama rute.
    Get.lazyPut<SellerDashboardController>(() => SellerDashboardController());
  }
}

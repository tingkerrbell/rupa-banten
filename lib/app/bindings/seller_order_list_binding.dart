import 'package:get/get.dart';

import '../../presentation/controller/seller_order_list_controller.dart';

/// Binding untuk halaman daftar pesanan masuk seller.
class SellerOrderListBinding extends Bindings {
  @override
  void dependencies() {
    // Tanpa fenix/permanent: dibuang bersama halaman.
    Get.lazyPut<SellerOrderListController>(() => SellerOrderListController());
  }
}

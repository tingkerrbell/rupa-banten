import 'package:get/get.dart';

import '../../presentation/controller/seller_product_list_controller.dart';

/// Binding untuk halaman daftar produk seller.
class SellerProductListBinding extends Bindings {
  @override
  void dependencies() {
    // Tanpa fenix/permanent: dibuang bersama halaman.
    Get.lazyPut<SellerProductListController>(
      () => SellerProductListController(),
    );
  }
}

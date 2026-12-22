import 'package:get/get.dart';

import '../../presentation/controller/seller_product_form_controller.dart';

/// Binding untuk halaman form tambah/edit produk seller.
class SellerProductFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SellerProductFormController>(
      () => SellerProductFormController(),
    );
  }
}

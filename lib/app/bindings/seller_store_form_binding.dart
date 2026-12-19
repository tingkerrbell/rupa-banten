import 'package:get/get.dart';

import '../../presentation/controller/seller_store_form_controller.dart';

/// Binding untuk halaman form buat/kelola toko (seller).
class SellerStoreFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SellerStoreFormController>(() => SellerStoreFormController());
  }
}

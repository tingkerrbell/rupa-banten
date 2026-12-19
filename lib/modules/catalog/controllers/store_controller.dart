import 'package:get/get.dart';

import '../../../data/models/product_model.dart';
import '../../../data/models/store_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/store_repository.dart';

// Daftar semua toko aktif
class StoreListController extends GetxController {
  final _repo = Get.find<StoreRepository>();

  final stores = <StoreModel>[].obs;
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
      final result = await _repo.getStores();
      stores.assignAll(result.where((s) => s.isActive));
    } catch (_) {
      error.value = 'Gagal memuat toko.';
    }
    isLoading.value = false;
  }
}

// Detail satu toko + produknya
class StoreDetailController extends GetxController {
  final _storeRepo = Get.find<StoreRepository>();
  final _productRepo = Get.find<ProductRepository>();

  final store = Rxn<StoreModel>();
  final products = <ProductModel>[].obs;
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
      final storeId = Get.arguments as String;
      store.value = await _storeRepo.getStoreById(storeId);
      final result = await _productRepo.getProducts(storeId: storeId);
      products.assignAll(result.where((p) => p.isActive));
      if (store.value == null) error.value = 'Toko tidak ditemukan.';
    } catch (_) {
      error.value = 'Gagal memuat toko.';
    }
    isLoading.value = false;
  }
}
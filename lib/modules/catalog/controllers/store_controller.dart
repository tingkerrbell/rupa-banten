import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../presentation/views/seller/utils/store_location_helper.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/store_dummy_location.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/store_model.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/store_repository.dart';

// Daftar semua toko aktif, diurutkan dari yang terdekat
class StoreListController extends GetxController {
  final _repo = Get.find<StoreRepository>();
  final _loc = LocationService();

  final stores = <StoreModel>[].obs;
  final userLoc = Rxn<UserLocation>();
  final distances = <String, double>{}.obs; // storeId -> km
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
      await urutkanByJarak();
    } catch (e, st) {
      debugPrint('STORES ERROR: $e\n$st');
      error.value = 'Gagal memuat toko.';
    }
    isLoading.value = false;
  }

  Future<void> urutkanByJarak() async {
    final me = await _loc.getLocation();
    userLoc.value = me;
    debugPrint('STORE USER LOC: ${me.lat}, ${me.lng} (real: ${me.isReal})');

    final d = <String, double>{};
    for (final s in stores) {
      final parsed = StoreLocationHelper.parse(s.address);

      final c = parsed.latitude != null && parsed.longitude != null
          ? [parsed.latitude!, parsed.longitude!]
          : coordsFor(s.name);
      debugPrint('STORE "${s.name}" -> coords: $c');
      if (c != null) d[s.id] = _loc.distanceKm(me, c[0], c[1]);
    }
    distances.assignAll(d);

    stores.sort(
      (a, b) =>
          (d[a.id] ?? double.infinity).compareTo(d[b.id] ?? double.infinity),
    );
    stores.refresh();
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

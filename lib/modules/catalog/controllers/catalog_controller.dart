import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../../../data/models/product_model.dart';
import '../../../data/repositories/product_repository.dart';

class CatalogController extends GetxController {
  final ProductRepository _repo = Get.find<ProductRepository>();

  final products = <ProductModel>[].obs; // semua produk dari Firestore
  final isLoading = false.obs;
  final error = ''.obs;
  final keyword = ''.obs; // isi kolom pencarian
  final category = ''.obs; // kategori terpilih, kosong = semua

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    isLoading.value = true;
    error.value = '';
    try {
      products.assignAll(await _repo.getProducts());
    } catch (e) {
      debugPrint('Katalog error: $e');
      error.value = 'Gagal memuat produk.';
    }
    isLoading.value = false;
  }

  // Daftar kategori diambil dari data produk
  List<String> get categories =>
      products.map((p) => p.categoryId).toSet().toList();

  // Produk setelah dicari dan difilter
  List<ProductModel> get filtered => products.where((p) {
        final cocokNama =
            p.name.toLowerCase().contains(keyword.value.toLowerCase());
        final cocokKategori =
            category.value.isEmpty || p.categoryId == category.value;
        return p.isActive && cocokNama && cocokKategori;
      }).toList();
}
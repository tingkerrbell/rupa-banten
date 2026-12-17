import '../models/product_model.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> getProducts({
    String? keyword,
    String? categoryId,
    String? storeId,
  });

  Future<ProductModel?> getProductById(String productId);

  Future<List<ProductModel>> getProductsBySeller(String sellerId);

  Future<void> createProduct(ProductModel product);

  Future<void> updateProduct(ProductModel product);

  Future<void> deleteProduct(String productId);

  Future<void> updateStock({
    required String productId,
    required int stock,
  });
}
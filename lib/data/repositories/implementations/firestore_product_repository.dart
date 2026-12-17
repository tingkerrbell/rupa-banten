
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/product_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../product_repository.dart';

class FirestoreProductRepository implements ProductRepository {
  final FirestoreProvider _provider;

  FirestoreProductRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  static const String _collection = 'products';

  @override
  Future<List<ProductModel>> getProducts({
    String? keyword,
    String? categoryId,
    String? storeId,
  }) async {
    Query<Map<String, dynamic>> query =
        _provider.collection(_collection);

    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    if (storeId != null && storeId.isNotEmpty) {
      query = query.where('storeId', isEqualTo: storeId);
    }

    final snapshot = await query.get();

    var products = snapshot.docs.map((doc) {
      return ProductModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();

    if (keyword != null && keyword.trim().isNotEmpty) {
      final search = keyword.trim().toLowerCase();

      products = products.where((product) {
        return product.name.toLowerCase().contains(search);
      }).toList();
    }

    return products;
  }

  @override
  Future<ProductModel?> getProductById(String productId) async {
    final snapshot = await _provider
        .document('$_collection/$productId')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return ProductModel.fromJson({
      ...snapshot.data()!,
      'id': snapshot.id,
    });
  }

  @override
  Future<List<ProductModel>> getProductsBySeller(
    String sellerId,
  ) async {
    final snapshot = await _provider
        .collection(_collection)
        .where('sellerId', isEqualTo: sellerId)
        .get();

    return snapshot.docs.map((doc) {
      return ProductModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<void> createProduct(ProductModel product) async {
    await _provider
        .document('$_collection/${product.id}')
        .set(product.toJson());
  }

  @override
  Future<void> updateProduct(ProductModel product) async {
    await _provider
        .document('$_collection/${product.id}')
        .update(product.toJson());
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _provider
        .document('$_collection/$productId')
        .delete();
  }

  @override
  Future<void> updateStock({
    required String productId,
    required int stock,
  }) async {
    await _provider
        .document('$_collection/$productId')
        .update({'stock': stock});
  }
}

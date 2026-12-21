import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../models/product_model.dart';
import '../../providers/local/sqlite_provider.dart';
import '../../providers/remote/firestore_provider.dart';
import '../product_repository.dart';

class FirestoreProductRepository implements ProductRepository {
  final FirestoreProvider _provider;
  final SQLiteProvider _sqliteProvider;

  FirestoreProductRepository({
    FirestoreProvider? provider,
    SQLiteProvider? sqliteProvider,
  }) : _provider = provider ?? FirestoreProvider(),
       _sqliteProvider = sqliteProvider ?? SQLiteProvider();

  static const String _collection = 'products';

  @override
  Future<List<ProductModel>> getProducts({
    String? keyword,
    String? categoryId,
    String? storeId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _provider.collection(_collection);

      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.where('categoryId', isEqualTo: categoryId);
      }

      if (storeId != null && storeId.isNotEmpty) {
        query = query.where('storeId', isEqualTo: storeId);
      }

      final snapshot = await query.get();

      var products = snapshot.docs.map((doc) {
        return ProductModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      // Simpan hasil remote ke cache.
      await _sqliteProvider.cacheProducts(products);

      if (keyword != null && keyword.trim().isNotEmpty) {
        final search = keyword.trim().toLowerCase();

        products = products.where((product) {
          return product.name.toLowerCase().contains(search);
        }).toList();
      }

      return products;
    } catch (error) {
      debugPrint('ProductRepository: memakai cache produk: $error');

      return _sqliteProvider.getCachedProducts(
        keyword: keyword,
        categoryId: categoryId?.isEmpty == true ? null : categoryId,
        storeId: storeId?.isEmpty == true ? null : storeId,
        activeOnly: false,
      );
    }
  }

  @override
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final snapshot = await _provider
          .document('$_collection/$productId')
          .get();

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      final product = ProductModel.fromJson({
        ...snapshot.data()!,
        'id': snapshot.id,
      });

      await _sqliteProvider.cacheProducts([product]);

      return product;
    } catch (error) {
      debugPrint('ProductRepository: memakai cache detail produk: $error');

      return _sqliteProvider.getCachedProductById(productId);
    }
  }

  @override
  Future<List<ProductModel>> getProductsBySeller(String sellerId) async {
    try {
      final snapshot = await _provider
          .collection(_collection)
          .where('sellerId', isEqualTo: sellerId)
          .get();

      final products = snapshot.docs.map((doc) {
        return ProductModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      await _sqliteProvider.cacheProducts(products);

      return products;
    } catch (error) {
      debugPrint('ProductRepository: memakai cache produk seller: $error');

      return _sqliteProvider.getCachedProductsBySeller(sellerId);
    }
  }

  @override
  Future<void> createProduct(ProductModel product) async {
    await _provider
        .document('$_collection/${product.id}')
        .set(product.toJson());

    await _sqliteProvider.cacheProducts([product]);
  }

  @override
  Future<void> updateProduct(ProductModel product) async {
    await _provider
        .document('$_collection/${product.id}')
        .update(product.toJson());

    await _sqliteProvider.cacheProducts([product]);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _provider.document('$_collection/$productId').delete();
  }

  @override
  Future<void> updateStock({
    required String productId,
    required int stock,
  }) async {
    await _provider.document('$_collection/$productId').update({
      'stock': stock,
    });

    final cachedProduct = await _sqliteProvider.getCachedProductById(productId);

    if (cachedProduct != null) {
      await _sqliteProvider.cacheProducts([
        ProductModel(
          id: cachedProduct.id,
          sellerId: cachedProduct.sellerId,
          storeId: cachedProduct.storeId,
          name: cachedProduct.name,
          description: cachedProduct.description,
          price: cachedProduct.price,
          stock: stock,
          imageUrls: cachedProduct.imageUrls,
          categoryId: cachedProduct.categoryId,
          isActive: cachedProduct.isActive,
          createdAt: cachedProduct.createdAt,
          updatedAt: cachedProduct.updatedAt,
        ),
      ]);
    }
  }
}

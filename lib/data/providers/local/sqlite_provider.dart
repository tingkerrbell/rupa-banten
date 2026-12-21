import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/cart_model.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../models/store_model.dart';

class SQLiteProvider {
  static const String _databaseName = 'rupa_banten.db';
  static const int _databaseVersion = 6;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await _createCartTable(db);
        await _createCacheTables(db);
        await _createOrderCacheTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            ALTER TABLE cart_items
            ADD COLUMN is_synced INTEGER NOT NULL DEFAULT 0
          ''');
        }

        if (oldVersion < 3) {
          await db.execute('''
            ALTER TABLE cart_items
            ADD COLUMN is_deleted INTEGER NOT NULL DEFAULT 0
          ''');
        }

        if (oldVersion < 4) {
          await db.execute('''
            CREATE UNIQUE INDEX IF NOT EXISTS
            idx_cart_buyer_product
            ON cart_items (buyer_id, product_id)
          ''');
        }

        if (oldVersion < 5) {
          await _createCacheTables(db);
        }

        if (oldVersion < 6) {
          await _createOrderCacheTable(db);
        }
      },
    );

    return _database!;
  }

  Future<void> _createCartTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        buyer_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        store_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        selected INTEGER NOT NULL DEFAULT 1,
        is_synced INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        UNIQUE(buyer_id, product_id)
      )
    ''');
  }

  Future<void> _createCacheTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_products (
        id TEXT PRIMARY KEY,
        seller_id TEXT NOT NULL,
        store_id TEXT NOT NULL,
        category_id TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_products_store
      ON cached_products(store_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_products_seller
      ON cached_products(seller_id)
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_stores (
        id TEXT PRIMARY KEY,
        owner_id TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_stores_owner
      ON cached_stores(owner_id)
    ''');
  }

  Future<void> _createOrderCacheTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_orders (
        id TEXT PRIMARY KEY,
        buyer_id TEXT NOT NULL,
        seller_id TEXT NOT NULL,
        created_at TEXT,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_orders_buyer
      ON cached_orders(buyer_id)
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_cached_orders_seller
      ON cached_orders(seller_id)
    ''');
  }

  // =========================
  // CART
  // =========================

  Future<List<CartItemModel>> getCartItems(String buyerId) async {
    final db = await database;

    final result = await db.query(
      'cart_items',
      where: 'buyer_id = ? AND is_deleted = 0',
      whereArgs: [buyerId],
    );

    return result.map((row) {
      return CartItemModel(
        productId: row['product_id'] as String,
        storeId: row['store_id'] as String,
        quantity: row['quantity'] as int,
        selected: (row['selected'] as int) == 1,
      );
    }).toList();
  }

  Future<void> addCartItem({
    required String buyerId,
    required CartItemModel item,
  }) async {
    final db = await database;

    final existing = await db.query(
      'cart_items',
      where: 'buyer_id = ? AND product_id = ?',
      whereArgs: [buyerId, item.productId],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final row = existing.first;

      if ((row['is_deleted'] as int) == 1) {
        await db.update(
          'cart_items',
          {
            'store_id': item.storeId,
            'quantity': item.quantity,
            'selected': item.selected ? 1 : 0,
            'is_synced': 0,
            'is_deleted': 0,
          },
          where: 'buyer_id = ? AND product_id = ?',
          whereArgs: [buyerId, item.productId],
        );
      } else {
        final currentQuantity = row['quantity'] as int;

        await db.update(
          'cart_items',
          {'quantity': currentQuantity + item.quantity, 'is_synced': 0},
          where: 'buyer_id = ? AND product_id = ?',
          whereArgs: [buyerId, item.productId],
        );
      }
    } else {
      await db.insert('cart_items', {
        'buyer_id': buyerId,
        'product_id': item.productId,
        'store_id': item.storeId,
        'quantity': item.quantity,
        'selected': item.selected ? 1 : 0,
        'is_synced': 0,
        'is_deleted': 0,
      });
    }
  }

  Future<void> updateCartItemQuantity({
    required String buyerId,
    required String productId,
    required int quantity,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {'quantity': quantity, 'is_synced': 0},
      where: 'buyer_id = ? AND product_id = ? AND is_deleted = 0',
      whereArgs: [buyerId, productId],
    );
  }

  Future<void> updateCartItemSelection({
    required String buyerId,
    required String productId,
    required bool selected,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {'selected': selected ? 1 : 0, 'is_synced': 0},
      where: 'buyer_id = ? AND product_id = ? AND is_deleted = 0',
      whereArgs: [buyerId, productId],
    );
  }

  Future<void> removeCartItem({
    required String buyerId,
    required String productId,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'buyer_id = ? AND product_id = ?',
      whereArgs: [buyerId, productId],
    );
  }

  Future<void> clearCart(String buyerId) async {
    final db = await database;

    await db.update(
      'cart_items',
      {'is_deleted': 1, 'is_synced': 0},
      where: 'buyer_id = ? AND is_deleted = 0',
      whereArgs: [buyerId],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedCartItems(
    String buyerId,
  ) async {
    final db = await database;

    return db.query(
      'cart_items',
      where: 'buyer_id = ? AND is_synced = 0',
      whereArgs: [buyerId],
    );
  }

  Future<void> markCartItemAsSynced({
    required String buyerId,
    required String productId,
    required String storeId,
    required int quantity,
    required int selected,
    required int isDeleted,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {'is_synced': 1},
      where: '''
        buyer_id = ?
        AND product_id = ?
        AND store_id = ?
        AND quantity = ?
        AND selected = ?
        AND is_deleted = ?
        AND is_synced = 0
      ''',
      whereArgs: [buyerId, productId, storeId, quantity, selected, isDeleted],
    );
  }

  Future<void> removeSyncedDeletedItems(String buyerId) async {
    final db = await database;

    await db.delete(
      'cart_items',
      where: 'buyer_id = ? AND is_deleted = 1 AND is_synced = 1',
      whereArgs: [buyerId],
    );
  }

  Future<int> deleteCartSyncTestItems(String buyerId) async {
    final db = await database;

    return db.delete(
      'cart_items',
      where: '''
        buyer_id = ?
        AND product_id LIKE ?
      ''',
      whereArgs: [buyerId, 'cart-sync-test-%'],
    );
  }

  // =========================
  // PRODUCT CACHE
  // =========================

  Future<void> cacheProducts(List<ProductModel> products) async {
    if (products.isEmpty) return;

    final db = await database;
    final batch = db.batch();
    final cachedAt = DateTime.now().toIso8601String();

    for (final product in products) {
      batch.insert('cached_products', {
        'id': product.id,
        'seller_id': product.sellerId,
        'store_id': product.storeId,
        'category_id': product.categoryId,
        'is_active': product.isActive ? 1 : 0,
        'payload': jsonEncode(product.toJson()),
        'cached_at': cachedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<ProductModel>> getCachedProducts({
    String? keyword,
    String? categoryId,
    String? storeId,
    String? sellerId,
    bool activeOnly = false,
  }) async {
    final db = await database;

    final conditions = <String>[];
    final arguments = <Object?>[];

    if (categoryId != null) {
      conditions.add('category_id = ?');
      arguments.add(categoryId);
    }

    if (storeId != null) {
      conditions.add('store_id = ?');
      arguments.add(storeId);
    }

    if (sellerId != null) {
      conditions.add('seller_id = ?');
      arguments.add(sellerId);
    }

    if (activeOnly) {
      conditions.add('is_active = 1');
    }

    final rows = await db.query(
      'cached_products',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
    );

    var products = rows.map((row) {
      final json = jsonDecode(row['payload'] as String);
      return ProductModel.fromJson(Map<String, dynamic>.from(json as Map));
    }).toList();

    if (keyword != null && keyword.trim().isNotEmpty) {
      final query = keyword.toLowerCase().trim();

      products = products.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
      }).toList();
    }

    return products;
  }

  Future<ProductModel?> getCachedProductById(String productId) async {
    final db = await database;

    final rows = await db.query(
      'cached_products',
      where: 'id = ?',
      whereArgs: [productId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final json = jsonDecode(rows.first['payload'] as String);

    return ProductModel.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<List<ProductModel>> getCachedProductsBySeller(String sellerId) {
    return getCachedProducts(sellerId: sellerId);
  }

  Future<void> deleteCachedProduct(String productId) async {
    final db = await database;

    await db.delete('cached_products', where: 'id = ?', whereArgs: [productId]);
  }

  // =========================
  // STORE CACHE
  // =========================

  Future<void> cacheStores(List<StoreModel> stores) async {
    if (stores.isEmpty) return;

    final db = await database;
    final batch = db.batch();
    final cachedAt = DateTime.now().toIso8601String();

    for (final store in stores) {
      batch.insert('cached_stores', {
        'id': store.id,
        'owner_id': store.ownerId,
        'is_active': store.isActive ? 1 : 0,
        'payload': jsonEncode(store.toJson()),
        'cached_at': cachedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<StoreModel>> getCachedStores({
    String? ownerId,
    bool activeOnly = false,
  }) async {
    final db = await database;

    final conditions = <String>[];
    final arguments = <Object?>[];

    if (ownerId != null) {
      conditions.add('owner_id = ?');
      arguments.add(ownerId);
    }

    if (activeOnly) {
      conditions.add('is_active = 1');
    }

    final rows = await db.query(
      'cached_stores',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
    );

    return rows.map((row) {
      final json = jsonDecode(row['payload'] as String);

      return StoreModel.fromJson(Map<String, dynamic>.from(json as Map));
    }).toList();
  }

  Future<StoreModel?> getCachedStoreById(String storeId) async {
    final db = await database;

    final rows = await db.query(
      'cached_stores',
      where: 'id = ?',
      whereArgs: [storeId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final json = jsonDecode(rows.first['payload'] as String);

    return StoreModel.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<StoreModel?> getCachedStoreByOwnerId(String ownerId) async {
    final db = await database;

    final rows = await db.query(
      'cached_stores',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final json = jsonDecode(rows.first['payload'] as String);

    return StoreModel.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<void> deleteCachedStore(String storeId) async {
    final db = await database;

    await db.delete('cached_stores', where: 'id = ?', whereArgs: [storeId]);
  }

  // =========================
  // ORDER CACHE
  // =========================

  Future<void> cacheOrders(List<OrderModel> orders) async {
    if (orders.isEmpty) return;

    final db = await database;
    final batch = db.batch();
    final cachedAt = DateTime.now().toIso8601String();

    for (final order in orders) {
      batch.insert('cached_orders', {
        'id': order.id,
        'buyer_id': order.buyerId,
        'seller_id': order.sellerId,
        'created_at': order.createdAt?.toIso8601String(),
        'payload': jsonEncode(order.toJson()),
        'cached_at': cachedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<OrderModel>> getCachedOrders({
    String? buyerId,
    String? sellerId,
  }) async {
    if (buyerId == null && sellerId == null) {
      return [];
    }

    final db = await database;

    final conditions = <String>[];
    final arguments = <Object?>[];

    if (buyerId != null) {
      conditions.add('buyer_id = ?');
      arguments.add(buyerId);
    }

    if (sellerId != null) {
      conditions.add('seller_id = ?');
      arguments.add(sellerId);
    }

    final rows = await db.query(
      'cached_orders',
      where: conditions.join(' AND '),
      whereArgs: arguments,
      orderBy: 'created_at DESC',
    );

    return rows.map((row) {
      final json = jsonDecode(row['payload'] as String);

      return OrderModel.fromJson(Map<String, dynamic>.from(json as Map));
    }).toList();
  }

  Future<OrderModel?> getCachedOrderById(String orderId) async {
    final db = await database;

    final rows = await db.query(
      'cached_orders',
      where: 'id = ?',
      whereArgs: [orderId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final json = jsonDecode(rows.first['payload'] as String);

    return OrderModel.fromJson(Map<String, dynamic>.from(json as Map));
  }

  // =========================
  // DATABASE
  // =========================

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}

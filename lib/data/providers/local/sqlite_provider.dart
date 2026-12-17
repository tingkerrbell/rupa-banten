
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../../models/cart_model.dart';

class SQLiteProvider {
  static const String _databaseName = 'rupa_banten.db';
  static const int _databaseVersion = 4;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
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
      },
    );

    return _database!;
  }

  // Mengambil item aktif milik buyer.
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

  // Menambahkan item atau menambah jumlah item.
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
          {
            'quantity': currentQuantity + item.quantity,
            'is_synced': 0,
          },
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

  // Mengubah jumlah item.
  Future<void> updateCartItemQuantity({
    required String buyerId,
    required String productId,
    required int quantity,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {
        'quantity': quantity,
        'is_synced': 0,
      },
      where: 'buyer_id = ? AND product_id = ? AND is_deleted = 0',
      whereArgs: [buyerId, productId],
    );
  }

  // Mengubah status pilihan item.
  Future<void> updateCartItemSelection({
    required String buyerId,
    required String productId,
    required bool selected,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {
        'selected': selected ? 1 : 0,
        'is_synced': 0,
      },
      where: 'buyer_id = ? AND product_id = ? AND is_deleted = 0',
      whereArgs: [buyerId, productId],
    );
  }

  // Menandai item terhapus agar bisa disinkronkan.
  Future<void> removeCartItem({
    required String buyerId,
    required String productId,
  }) async {
    final db = await database;

    await db.update(
      'cart_items',
      {
        'is_deleted': 1,
        'is_synced': 0,
      },
      where: 'buyer_id = ? AND product_id = ?',
      whereArgs: [buyerId, productId],
    );
  }

  // Menandai seluruh item sebagai terhapus.
  Future<void> clearCart(String buyerId) async {
    final db = await database;

    await db.update(
      'cart_items',
      {
        'is_deleted': 1,
        'is_synced': 0,
      },
      where: 'buyer_id = ? AND is_deleted = 0',
      whereArgs: [buyerId],
    );
  }

  // Mengambil seluruh perubahan yang belum tersinkronisasi.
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

  // Menandai item tersinkronisasi hanya jika datanya belum berubah.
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
      whereArgs: [
        buyerId,
        productId,
        storeId,
        quantity,
        selected,
        isDeleted,
      ],
    );
  }

  // Membersihkan tombstone setelah penghapusan berhasil disinkronkan.
  Future<void> removeSyncedDeletedItems(String buyerId) async {
    final db = await database;

    await db.delete(
      'cart_items',
      where: 'buyer_id = ? AND is_deleted = 1 AND is_synced = 1',
      whereArgs: [buyerId],
    );
  }

  // Menghapus item dummy Cart Sync untuk buyer tertentu.
  Future<int> deleteCartSyncTestItems(String buyerId) async {
    final db = await database;

    return db.delete(
      'cart_items',
      where: '''
        buyer_id = ?
        AND product_id LIKE ?
      ''',
      whereArgs: [
        buyerId,
        'cart-sync-test-%',
      ],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}


import 'dart:async';

import '../../data/models/cart_model.dart';
import '../../data/providers/local/connectivity_plus.dart';
import '../../data/providers/local/sqlite_provider.dart';
import '../../data/repositories/cart_repository.dart';

class CartSyncService {
  final SQLiteProvider _sqliteProvider;
  final CartRepository _cartRepository;
  final ConnectivityProvider _connectivityProvider;

  StreamSubscription<bool>? _connectivitySubscription;

  bool _isSyncing = false;
  bool _syncRequested = false;

  CartSyncService({
    required SQLiteProvider sqliteProvider,
    required CartRepository cartRepository,
    required ConnectivityProvider connectivityProvider,
  })  : _sqliteProvider = sqliteProvider,
        _cartRepository = cartRepository,
        _connectivityProvider = connectivityProvider;

  void startListening(String buyerId) {
    _connectivitySubscription?.cancel();

    _connectivitySubscription =
        _connectivityProvider.onConnectivityChanged.listen((connected) {
      if (connected) {
        unawaited(syncCart(buyerId));
      }
    });
  }

  Future<void> syncCart(String buyerId) async {
    if (buyerId.isEmpty) return;

    if (_isSyncing) {
      _syncRequested = true;
      return;
    }

    _isSyncing = true;

    try {
      do {
        _syncRequested = false;

        final connected = await _connectivityProvider.isConnected;
        if (!connected) break;

        final unsyncedItems =
            await _sqliteProvider.getUnsyncedCartItems(buyerId);

        if (unsyncedItems.isEmpty) break;

        final remoteCart = await _cartRepository.getCart(buyerId);
        final items = remoteCart?.items.toList() ?? [];

        for (final row in unsyncedItems) {
          final productId = row['product_id'] as String;
          final isDeleted = (row['is_deleted'] as int) == 1;

          final index = items.indexWhere(
            (item) => item.productId == productId,
          );

          if (isDeleted) {
            if (index != -1) {
              items.removeAt(index);
            }
            continue;
          }

          final localItem = CartItemModel(
            productId: productId,
            storeId: row['store_id'] as String,
            quantity: row['quantity'] as int,
            selected: (row['selected'] as int) == 1,
          );

          if (index != -1) {
            items[index] = localItem;
          } else {
            items.add(localItem);
          }
        }

        await _cartRepository.saveCart(
          CartModel(
            id: buyerId,
            buyerId: buyerId,
            items: items,
            updatedAt: DateTime.now(),
          ),
        );

        for (final row in unsyncedItems) {
          await _sqliteProvider.markCartItemAsSynced(
            buyerId: buyerId,
            productId: row['product_id'] as String,
            storeId: row['store_id'] as String,
            quantity: row['quantity'] as int,
            selected: row['selected'] as int,
            isDeleted: row['is_deleted'] as int,
          );
        }

        await _sqliteProvider.removeSyncedDeletedItems(buyerId);

        // Periksa kembali perubahan lokal yang mungkin terjadi
        // selama proses penyimpanan ke Firestore.
        final remainingItems =
            await _sqliteProvider.getUnsyncedCartItems(buyerId);

        if (remainingItems.isNotEmpty) {
          _syncRequested = true;
        }
      } while (_syncRequested);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> stopListening() async {
    await _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }
}

import 'package:flutter/foundation.dart';

import '../../models/store_model.dart';
import '../../providers/local/sqlite_provider.dart';
import '../../providers/remote/firestore_provider.dart';
import '../store_repository.dart';

class FirestoreStoreRepository implements StoreRepository {
  final FirestoreProvider _provider;
  final SQLiteProvider _sqliteProvider;

  FirestoreStoreRepository({
    FirestoreProvider? provider,
    SQLiteProvider? sqliteProvider,
  }) : _provider = provider ?? FirestoreProvider(),
       _sqliteProvider = sqliteProvider ?? SQLiteProvider();

  static const String _collection = 'stores';

  @override
  Future<List<StoreModel>> getStores() async {
    try {
      final snapshot = await _provider.collection(_collection).get();

      final stores = snapshot.docs.map((doc) {
        return StoreModel.fromJson({...doc.data(), 'id': doc.id});
      }).toList();

      await _sqliteProvider.cacheStores(stores);

      return stores;
    } catch (error) {
      debugPrint('StoreRepository: memakai cache toko: $error');
      return _sqliteProvider.getCachedStores();
    }
  }

  @override
  Future<StoreModel?> getStoreById(String storeId) async {
    try {
      final snapshot = await _provider.document('$_collection/$storeId').get();

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      final store = StoreModel.fromJson({
        ...snapshot.data()!,
        'id': snapshot.id,
      });

      await _sqliteProvider.cacheStores([store]);

      return store;
    } catch (error) {
      debugPrint('StoreRepository: memakai cache detail toko: $error');
      return _sqliteProvider.getCachedStoreById(storeId);
    }
  }

  @override
  Future<StoreModel?> getStoreByOwnerId(String ownerId) async {
    try {
      final snapshot = await _provider
          .collection(_collection)
          .where('ownerId', isEqualTo: ownerId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      final doc = snapshot.docs.first;

      final store = StoreModel.fromJson({...doc.data(), 'id': doc.id});

      await _sqliteProvider.cacheStores([store]);

      return store;
    } catch (error) {
      debugPrint('StoreRepository: memakai cache toko seller: $error');
      return _sqliteProvider.getCachedStoreByOwnerId(ownerId);
    }
  }

  @override
  Future<void> createStore(StoreModel store) async {
    await _provider.document('$_collection/${store.id}').set(store.toJson());

    await _sqliteProvider.cacheStores([store]);
  }

  @override
  Future<void> updateStore(StoreModel store) async {
    await _provider.document('$_collection/${store.id}').update(store.toJson());

    await _sqliteProvider.cacheStores([store]);
  }

  @override
  Future<void> deleteStore(String storeId) async {
    await _provider.document('$_collection/$storeId').delete();
    await _sqliteProvider.deleteCachedStore(storeId);
  }
}

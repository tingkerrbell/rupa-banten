

import '../../models/store_model.dart';
import '../../providers/remote/firestore_provider.dart';
import '../store_repository.dart';

class FirestoreStoreRepository implements StoreRepository {
  final FirestoreProvider _provider;

  FirestoreStoreRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  static const String _collection = 'stores';

  @override
  Future<List<StoreModel>> getStores() async {
    final snapshot = await _provider.collection(_collection).get();

    return snapshot.docs.map((doc) {
      return StoreModel.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    }).toList();
  }

  @override
  Future<StoreModel?> getStoreById(String storeId) async {
    final snapshot = await _provider
        .document('$_collection/$storeId')
        .get();

    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return StoreModel.fromJson({
      ...snapshot.data()!,
      'id': snapshot.id,
    });
  }

  @override
  Future<StoreModel?> getStoreByOwnerId(String ownerId) async {
    final snapshot = await _provider
        .collection(_collection)
        .where('ownerId', isEqualTo: ownerId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;

    return StoreModel.fromJson({
      ...doc.data(),
      'id': doc.id,
    });
  }

  @override
  Future<void> createStore(StoreModel store) async {
    await _provider
        .document('$_collection/${store.id}')
        .set(store.toJson());
  }

  @override
  Future<void> updateStore(StoreModel store) async {
    await _provider
        .document('$_collection/${store.id}')
        .update(store.toJson());
  }

  @override
  Future<void> deleteStore(String storeId) async {
    await _provider.document('$_collection/$storeId').delete();
  }
}
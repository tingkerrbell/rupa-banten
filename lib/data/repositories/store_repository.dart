import '../models/store_model.dart';

abstract class StoreRepository {
  Future<List<StoreModel>> getStores();

  Future<StoreModel?> getStoreById(String storeId);

  Future<StoreModel?> getStoreByOwnerId(String ownerId);

  Future<void> createStore(StoreModel store);

  Future<void> updateStore(StoreModel store);

  Future<void> deleteStore(String storeId);
}

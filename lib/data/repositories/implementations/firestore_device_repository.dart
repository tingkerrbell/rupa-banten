
import '../../providers/remote/firestore_provider.dart';
import '../device_repository.dart';

class FirestoreDeviceRepository implements DeviceRepository {
  final FirestoreProvider _provider;

  FirestoreDeviceRepository({
    FirestoreProvider? provider,
  }) : _provider = provider ?? FirestoreProvider();

  @override
  Future<void> saveDevice({
    required String uid,
    required String installationId,
    required String platform,
  }) async {
    final reference = _provider.document(
      'users/$uid/devices/$installationId',
    );

    final snapshot = await reference.get();
    final now = DateTime.now();

    if (snapshot.exists) {
      await reference.update({
        'installationId': installationId,
        'platform': platform,
        'updatedAt': now,
      });
    } else {
      await reference.set({
        'installationId': installationId,
        'platform': platform,
        'createdAt': now,
        'updatedAt': now,
      });
    }
  }

  @override
  Future<void> removeDevice({
    required String uid,
    required String installationId,
  }) async {
    await _provider
        .document('users/$uid/devices/$installationId')
        .delete();
  }
}

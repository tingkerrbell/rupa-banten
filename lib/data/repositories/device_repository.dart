
abstract class DeviceRepository {
  Future<void> saveDevice({
    required String uid,
    required String installationId,
    required String platform,
  });

  Future<void> removeDevice({
    required String uid,
    required String installationId,
  });
}

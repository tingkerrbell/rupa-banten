import 'dart:async';

import 'package:geolocator/geolocator.dart';

class StoreLocationResult {
  const StoreLocationResult({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class StoreLocationException implements Exception {
  const StoreLocationException(this.message);

  final String message;

  @override
  String toString() => 'StoreLocationException: $message';
}

/// Pembungkus tipis di atas geolocator untuk GPS asli perangkat.
class StoreLocationService {
  const StoreLocationService();

  static const String serviceDisabledMessage =
      'Layanan lokasi tidak aktif. Aktifkan GPS/lokasi di pengaturan perangkat.';
  static const String permissionDeniedMessage =
      'Izin lokasi ditolak. Berikan izin lokasi untuk mengambil koordinat.';
  static const String permissionPermanentlyDeniedMessage =
      'Izin lokasi ditolak permanen. Aktifkan lewat pengaturan aplikasi.';
  static const String timeoutMessage =
      'Lokasi tidak dapat diambil (timeout). Coba lagi di area terbuka.';
  static const String failedMessage =
      'Gagal mengambil lokasi. Periksa GPS lalu coba lagi.';

  Future<StoreLocationResult> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw const StoreLocationException(serviceDisabledMessage);

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw const StoreLocationException(permissionDeniedMessage);
      }
      if (permission == LocationPermission.deniedForever) {
        throw const StoreLocationException(permissionPermanentlyDeniedMessage);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      return StoreLocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on StoreLocationException {
      rethrow;
    } on TimeoutException {
      throw const StoreLocationException(timeoutMessage);
    } catch (e) {
      throw const StoreLocationException(failedMessage);
    }
  }
}

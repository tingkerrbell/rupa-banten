import 'dart:async';

import 'package:geocoding/geocoding.dart';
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

class StoreLocationService {
  const StoreLocationService();
  static final Geocoding _geocoding = Geocoding();
  static const String serviceDisabledMessage =
      'Layanan lokasi tidak aktif. Aktifkan GPS perangkat.';
  static const String permissionDeniedMessage =
      'Izin lokasi ditolak. Berikan izin lokasi untuk mengambil koordinat.';
  static const String permissionPermanentlyDeniedMessage =
      'Izin lokasi ditolak permanen. Aktifkan lewat pengaturan aplikasi.';
  static const String timeoutMessage =
      'Lokasi tidak dapat diambil (timeout). Coba lagi.';
  static const String failedMessage =
      'Gagal mengambil lokasi. Periksa GPS lalu coba lagi.';
  static const String addressNotFoundMessage =
      'Alamat tidak berhasil dipetakan. Lengkapi alamat atau gunakan GPS.';
  static const String reverseGeocodeMessage =
      'Koordinat didapat, tetapi alamat otomatis tidak berhasil ditemukan.';

  Future<StoreLocationResult> getCurrentLocation() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        throw const StoreLocationException(serviceDisabledMessage);
      }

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
    } catch (_) {
      throw const StoreLocationException(failedMessage);
    }
  }

  // Mengubah alamat manual menjadi koordinat.
  Future<StoreLocationResult> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await _geocoding.locationFromAddress(address);

      if (locations.isEmpty) {
        throw const StoreLocationException(addressNotFoundMessage);
      }

      final result = locations.first;

      return StoreLocationResult(
        latitude: result.latitude,
        longitude: result.longitude,
      );
    } on StoreLocationException {
      rethrow;
    } catch (_) {
      throw const StoreLocationException(addressNotFoundMessage);
    }
  }

  // Mengubah koordinat GPS menjadi alamat yang bisa dibaca.
  Future<String> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isEmpty) {
        throw const StoreLocationException(reverseGeocodeMessage);
      }

      final place = placemarks.first;

      final parts = <String>[
        place.street ?? '',
        place.subLocality ?? '',
        place.locality ?? '',
        place.subAdministrativeArea ?? '',
        place.administrativeArea ?? '',
      ].map((part) => part.trim()).where((part) => part.isNotEmpty).toList();

      final uniqueParts = <String>[];
      for (final part in parts) {
        if (!uniqueParts.any(
          (existing) => existing.toLowerCase() == part.toLowerCase(),
        )) {
          uniqueParts.add(part);
        }
      }

      if (uniqueParts.isEmpty) {
        throw const StoreLocationException(reverseGeocodeMessage);
      }

      return uniqueParts.join(', ');
    } on StoreLocationException {
      rethrow;
    } catch (_) {
      throw const StoreLocationException(reverseGeocodeMessage);
    }
  }
}

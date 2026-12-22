import 'package:geolocator/geolocator.dart';

class UserLocation {
  UserLocation(this.lat, this.lng, {this.isReal = true});
  final double lat, lng;
  final bool isReal; // false = pakai lokasi cadangan
}

class LocationService {
  // Cadangan kalau GPS mati / izin ditolak: Cilegon
  static final fallback = UserLocation(-6.0025, 106.0111, isReal: false);

  Future<UserLocation> getLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return fallback;

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return fallback;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      return UserLocation(pos.latitude, pos.longitude);
    } catch (_) {
      return fallback;
    }
  }

  /// Jarak dalam km
  double distanceKm(UserLocation from, double lat, double lng) =>
      Geolocator.distanceBetween(from.lat, from.lng, lat, lng) / 1000;
}

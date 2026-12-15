import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Mengambil lokasi dengan prioritas kecepatan.
  /// Menggunakan cache terlebih dahulu, kemudian GPS baru.
  /// Jika GPS timeout, gunakan cache yang masih layak.
  Future<Position> getLatestLocationLightweight() async {
    // 1. Cek GPS
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('GPS_MATI');
    }

    // 2. Cek permission
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception(
        permission == LocationPermission.deniedForever
            ? 'PERMISSION_PERMANEN'
            : 'PERMISSION_DITOLAK',
      );
    }

    // 3. Ambil cache lokasi terakhir
    final lastPosition = await Geolocator.getLastKnownPosition();

    // Cache sangat baru: langsung gunakan
    if (_isUsable(
      lastPosition,
      maxAge: const Duration(seconds: 30),
      maxAccuracy: 50,
    )) {
      return lastPosition!;
    }

    // 4. Minta lokasi GPS baru
    try {
      final currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );

      return currentPosition;
    } catch (e) {
      // 5. Jika gagal, coba gunakan cache yang masih layak
      if (_isUsable(
        lastPosition,
        maxAge: const Duration(minutes: 5),
        maxAccuracy: 100,
      )) {
        return lastPosition!;
      }

      if (e is TimeoutException) {
        throw Exception(
          'GPS_TIMEOUT: Tidak mendapatkan lokasi dalam 20 detik.',
        );
      }

      throw Exception('GPS_ERROR: $e');
    }
  }

  /// Validasi kelayakan cache lokasi
  bool _isUsable(
    Position? position, {
    required Duration maxAge,
    required double maxAccuracy,
  }) {
    if (position == null) return false;

    final age = DateTime.now().difference(position.timestamp);

    return age.inSeconds >= 0 &&
        age <= maxAge &&
        position.accuracy <= maxAccuracy;
  }
}

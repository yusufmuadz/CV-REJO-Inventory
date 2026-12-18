import 'dart:async';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getLatestLocationLightweight() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('GPS_MATI');
    }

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

    // 1. Ambil cache
    final lastPosition = await Geolocator.getLastKnownPosition();

    // 2. Gunakan cache jika masih layak
    if (_isUsable(
      lastPosition,
      maxAge: const Duration(minutes: 2),
      maxAccuracy: 50,
    )) {
      return lastPosition!;
    }

    // 3. Minta lokasi terbaru
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } on TimeoutException {
      // 4. Fallback cache
      if (_isUsable(
        lastPosition,
        maxAge: const Duration(minutes: 5),
        maxAccuracy: 100,
      )) {
        return lastPosition!;
      }

      throw Exception('GPS_TIMEOUT');
    }
  }

  bool _isUsable(
    Position? position, {
    required Duration maxAge,
    required double maxAccuracy,
  }) {
    if (position == null) return false;

    final age = DateTime.now().difference(position.timestamp);

    return age >= Duration.zero &&
        age <= maxAge &&
        position.accuracy <= maxAccuracy;
  }
}

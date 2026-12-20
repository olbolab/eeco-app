import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

typedef GeoPoint = ({double lat, double lng});

/// Поточне місце пристрою для геоперевірки відмітки присутності. `null` — немає дозволу, служба вимкнена або місце не визначилось.
/// Запитується лише тоді, коли сервер сам вимагає координати (`attendance.location_required`).
final locationProvider = Provider<Future<GeoPoint?> Function()>((ref) => () async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return null;
    final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)));
    return (lat: p.latitude, lng: p.longitude);
  } catch (_) {
    return null;
  }
});

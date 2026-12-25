import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'app_failure.dart';

Future<LatLng> currentLocation() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const AppFailure('Lokasi di HP masih mati. Nyalakan dulu.');
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const AppFailure('Izin lokasi ditolak. Geser peta secara manual.');
  }
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
  );
  return LatLng(position.latitude, position.longitude);
}

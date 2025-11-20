import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  Future<bool> ensurePermissions() async {
    final status = await Permission.locationWhenInUse.status;
    if (status.isDenied || status.isRestricted) {
      final r = await Permission.locationWhenInUse.request();
      if (!r.isGranted) return false;
    }

    final bg = await Permission.locationAlways.status;
    if (!bg.isGranted) {
      final r2 = await Permission.locationAlways.request();
      if (!r2.isGranted) {
      }
    }
    return true;
  }

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are denied');
      }
    }

    return Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation);
  }

  double distanceBetween(
      double startLat, double startLon, double endLat, double endLon) =>
      Geolocator.distanceBetween(startLat, startLon, endLat, endLon);
}

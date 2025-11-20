import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../model/location_point.dart';
import '../service/db_service.dart';
import '../service/location_services.dart';

class LocationController extends GetxController {
  final RxList<LocationPoint> points = <LocationPoint>[].obs;
  final DBService _db = DBService();
  final LocationService _loc = LocationService();

  @override
  void onInit() {
    super.onInit();
    loadPoints();
  }

  Future<void> loadPoints() async {
    final list = await _db.getAllLocations();
    points.assignAll(list);
  }

  Future<void> addCurrentLocation() async {
    final pos = await _loc.getCurrentPosition();
    final p = LocationPoint(
      latitude: pos.latitude,
      longitude: pos.longitude,
      timestamp: pos.timestamp ?? DateTime.now(),
    );
    await _db.insertLocation(p);
    points.add(p);
  }

  List<double> consecutiveDistancesMeters() {
    final res = <double>[];
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final d = Geolocator.distanceBetween(
          a.latitude, a.longitude, b.latitude, b.longitude);
      res.add(d);
    }
    return res;
  }

  Future<List<String>> checkGeofenceHits(List<Map<String, dynamic>> geofences) async {
    final hits = <String>[];
    if (points.isEmpty) return hits;
    final last = points.last;
    for (final gf in geofences) {
      final d = Geolocator.distanceBetween(
          last.latitude, last.longitude, gf['lat'], gf['lon']);
      if (d <= (gf['radius'] as double)) {
        hits.add(gf['id']);
      }
    }
    return hits;
  }
  Future<void> clearAllLocations() async {
    await _db.clearAll();
    points.clear();
  }

}

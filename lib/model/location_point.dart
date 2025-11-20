import 'package:uuid/uuid.dart';

class LocationPoint {
  final String id;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  LocationPoint({
    String? id,
    required this.latitude,
    required this.longitude,
    DateTime? timestamp,
  })  : id = id ?? Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': timestamp.toIso8601String(),
  };

  factory LocationPoint.fromMap(Map<String, dynamic> m) => LocationPoint(
      id: m['id'],
      latitude: m['latitude'],
      longitude: m['longitude'],
      timestamp: DateTime.parse(m['timestamp']));
}

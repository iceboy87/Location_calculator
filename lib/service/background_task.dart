import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:workmanager/workmanager.dart';
import '../model/location_point.dart';
import 'db_service.dart';
import 'location_services.dart';

const String BACKGROUND_TASK = 'bgLocationTaskV1';


void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
    if (task == BACKGROUND_TASK) {
      try {
        final locService = LocationService();
        final pos = await locService.getCurrentPosition();

        final locationPoint = LocationPoint(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          latitude: pos.latitude,
          longitude: pos.longitude,
          timestamp: pos.timestamp ?? DateTime.now(),
        );

        final dbService = DBService();
        await dbService.insertLocation(locationPoint);

      } catch (e) {
        print("Background Location Error: $e");
      }
    }
    return Future.value(true);
  });
}

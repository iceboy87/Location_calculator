import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class TrackingPage extends StatefulWidget {
  @override
  _TrackingPageState createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  Position? currentPosition;
  bool isTracking = false;
  Stream<Position>? positionStream;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> startTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check service
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar("Location Disabled", "Please enable GPS");
      return;
    }

    // Check permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar("Denied", "Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar("Error", "Location permission permanently denied");
      return;
    }

    // Start streaming
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );

    positionStream!.listen((Position pos) {
      setState(() {
        currentPosition = pos;
      });
    });

    setState(() {
      isTracking = true;
    });
  }

  void stopTracking() {
    setState(() {
      isTracking = false;
      currentPosition = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Tracking"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),


            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue, width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    isTracking ? "Tracking Active" : "Tracking Stopped",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isTracking ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentPosition == null
                        ? "No Live Location"
                        : "Latitude: ${currentPosition!.latitude}\n"
                        "Longitude: ${currentPosition!.longitude}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),


            ElevatedButton(
              onPressed: () {
                if (isTracking) {
                  stopTracking();
                } else {
                  startTracking();
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                backgroundColor: isTracking ? Colors.red : Colors.green,
              ),
              child: Text(
                isTracking ? "Stop Tracking" : "Start Tracking",
                style: const TextStyle(fontSize: 18),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controller/location_controller.dart';

class LocationsListPage extends StatelessWidget {
  final lc = Get.find<LocationController>();
  final df = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Stored Locations',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep, color: Colors.white),
            tooltip: "Clear All",
            onPressed: () {
              Get.defaultDialog(
                title: "Clear All?",
                middleText: "Are you sure you want to delete all stored locations?",
                confirm: ElevatedButton(
                  onPressed: () async {
                    await lc.clearAllLocations();   // ⭐ CALL CLEAR FUNCTION
                    Get.back();
                  },
                  child: Text("Yes, Clear"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
                cancel: TextButton(
                  onPressed: () => Get.back(),
                  child: Text("Cancel"),
                ),
              );
            },
          ),
        ],
      ),

      body: Obx(() {
        final points = lc.points;
        final distances = lc.consecutiveDistancesMeters();

        if (points.isEmpty) {
          return Center(
            child: Text(
              "No locations stored yet",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: points.length * 2 - 1,
          itemBuilder: (context, idx) {
            if (idx.isEven) {
              final pi = points[idx ~/ 2];

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                margin: EdgeInsets.only(bottom: 12),
                shadowColor: Colors.deepPurpleAccent.withOpacity(0.3),
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple.shade400, Colors.blueAccent.shade200],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white.withOpacity(0.9),
                        child: Icon(Icons.location_on, color: Colors.red, size: 30),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${pi.latitude.toStringAsFixed(6)}, ${pi.longitude.toStringAsFixed(6)}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              df.format(pi.timestamp),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              final di = distances[idx ~/ 2];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Container(
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.linear_scale, color: Colors.orange.shade700),
                        SizedBox(width: 12),
                        Text(
                          "Distance to next: ${di.toStringAsFixed(1)} m",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.orange.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          },
        );
      }),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () async {
          await lc.addCurrentLocation();
        },
        child: Icon(Icons.add_location_alt, color: Colors.white),
      ),
    );
  }
}

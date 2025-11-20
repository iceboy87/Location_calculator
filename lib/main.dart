import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location_finder/pages/home.dart';
import 'package:location_finder/pages/location_list.dart';
import 'package:location_finder/pages/login_page.dart';
import 'package:location_finder/pages/sigup_page.dart';
import 'package:location_finder/pages/trackingpage.dart';
import 'package:location_finder/service/background_task.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:workmanager/workmanager.dart';
import 'controller/auth_controller.dart';
import 'controller/location_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Workmanager().initialize(callbackDispatcher);
  Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: false,
  );

  Workmanager().registerPeriodicTask(
    "uniqueBgLocationTask",
    BACKGROUND_TASK,
    frequency: Duration(minutes: 15),
    initialDelay: Duration(seconds: 10),
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());
  final LocationController lc = Get.put(LocationController());

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (context, orientation, deviceType) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Tracking App',
        getPages: [
          GetPage(name: '/login', page: () => LoginPage()),
          GetPage(name: '/signup', page: () => SignUpPage()),
          GetPage(name: '/home', page: () => HomePage()),
          GetPage(name: '/locations', page: () => LocationsListPage()),
          GetPage(name: '/tracking', page: () => TrackingPage()),
        ],

        home: Obx(() {
          if (authController.user.value != null) {
            return HomePage();
          } else {
            return LoginPage();
          }
        }),
      );
    });
  }
}

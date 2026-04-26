import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'screens/splashScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Firebase init
  await Firebase.initializeApp();

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // 🔔 طلب إذن الإشعارات
  await messaging.requestPermission();

  // 🔥 جلب Device Token
  String? token = await messaging.getToken();
  print("🔥 DEVICE TOKEN: $token");

  // 🔄 لو التوكن اتغير
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    print("🔄 UPDATED TOKEN: $newToken");
  });

  // SharedPreferences
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sky Monitor App',
      home: SplashScreen(isLoggedIn: isLoggedIn),
    );
  }
}
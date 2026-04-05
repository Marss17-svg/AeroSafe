import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';  // ← TAMBAH
import 'dart:io' show Platform;
import 'pages/home_page.dart';
import 'services/background_service.dart';

final FlutterLocalNotificationsPlugin notifications = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ INIT NOTIFIKASI
  await initNotifications();

  // 🟢 Background service
  if (!kIsWeb && Platform.isAndroid) {
    startService();
  }

  runApp(MyApp());
}

// ✅ FUNGSI INIT NOTIFIKASI
Future<void> initNotifications() async {
  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings settings = InitializationSettings(
    android: androidSettings,
  );

  await notifications.initialize(settings);
  debugPrint("✅ Notifikasi initialized!");
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air Monitoring',
      debugShowCheckedModeBanner: false,  // Fix typo
      home: HomePage(),
    );
  }
}
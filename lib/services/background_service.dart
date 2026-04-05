import 'dart:async';
import 'dart:convert';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  // 🔔 Init notifications
  final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // ✅ CORRECT BACKGROUND TIMER
  Timer.periodic(Duration(seconds: 5), (timer) async {  // 5 detik
    try {
      final response = await http.get(Uri.parse(
          "https://api.thingspeak.com/channels/3304968/feeds.json?api_key=OBQ1A3BZ0G41VMPF&results=1"
      )).timeout(Duration(seconds: 3));  // 3 detik timeout!

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['feeds'] != null && data['feeds'].isNotEmpty) {
          final feed = data['feeds'][0];
          final status = feed['field5']?.toString() ?? "0";

          // 🚨 CRITICAL + WARNING
          if (status == "3" || status == "2") {  // Tambah WARNING
            await notifications.show(
              0,
              status == "3" ? "🚨 EMERGENCY!" : "⚠️ WARNING!",
              status == "3"
                  ? "Kualitas udara KRITIS! Evakuasi SEKARANG!"
                  : "Kualitas udara WARNING. Ventilasi segera!",
              NotificationDetails(
                android: AndroidNotificationDetails(
                  'critical_channel',
                  'Air Quality Alerts',
                  channelDescription: 'Real-time air quality monitoring',
                  importance: Importance.max,
                  priority: Priority.high,
                  icon: '@mipmap/ic_launcher',
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      print("Background service error: $e");
    }
  });
}

void startService() {
  final service = FlutterBackgroundService();
  service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: false,
    ),
    iosConfiguration: IosConfiguration(),
  );
}
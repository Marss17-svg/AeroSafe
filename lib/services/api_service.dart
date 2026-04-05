import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/sensor_model.dart';
import '../models/history_model.dart';

class ApiService {
  static const String channelId = "3304968";
  static const String readApiKey = "OBQ1A3BZ0G41VMPF";

  // ✅ FIXED: NO MORE ANIMATION - Pure data only
  static const String latestUrl = "https://api.thingspeak.com/channels/$channelId/feeds.json?api_key=$readApiKey&results=1";
  static const String historyUrl = "https://api.thingspeak.com/channels/$channelId/feeds.json?api_key=$readApiKey&results=100";

  // ⭐ CACHE & THROTTLE - No spam requests
  static SensorData? _latestCache;
  static DateTime? _lastFetchTime;
  static const Duration _cacheDuration = Duration(
      seconds: 25); // Match Python 30s
  static Timer? _refreshTimer;

  /// ⭐ SUPER CLEAN - No animation, instant data
  static Future<SensorData?> fetchLatest({bool forceRefresh = false}) async {
    try {
      // ✅ CACHE HIT - Instant return (95% cases)
      if (!forceRefresh &&
          _latestCache != null &&
          _lastFetchTime != null &&
          DateTime.now().difference(_lastFetchTime!) < _cacheDuration) {
        return _latestCache;
      }

      final response = await http.get(Uri.parse(latestUrl)).timeout(
          Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['feeds']?.isNotEmpty ?? false) {
          final sensorData = SensorData.fromJson(data['feeds'].last);

          // ✅ UPDATE CACHE
          _latestCache = sensorData;
          _lastFetchTime = DateTime.now();

          // Auto refresh every 25s
          _scheduleRefresh();

          return sensorData;
        }
      }
      return _latestCache; // Fallback to cache
    } catch (e) {
      print("💥 API Error: $e");
      return _latestCache; // Always return cache on error
    }
  }

  /// ⭐ BACKGROUND AUTO REFRESH - No UI blocking
  static void _scheduleRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(_cacheDuration, () {
      fetchLatest(forceRefresh: true);
    });
  }

  /// ⭐ History - Only when needed
  static Future<List<HistoryData>> fetchHistory() async {
    try {
      // ✅ FORCE 100 DATA!
      final response = await http.get(Uri.parse(
          "https://api.thingspeak.com/channels/$channelId/feeds.json?api_key=$readApiKey&results=100"
      )).timeout(Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final feeds = data['feeds'] as List<dynamic>? ?? [];

        print("📊 [API] Raw feeds: ${feeds.length}"); // DEBUG!

        final historyData = feeds
            .where((feed) => feed != null) // Skip null feeds
            .take(100) // MAX 100
            .map((feed) => HistoryData.fromJson(feed))
            .where((data) =>
        data.suhu > 0 && // Valid data only
            data.kelembaban > 0
        )
            .toList();

        print("✅ [API] Processed history: ${historyData.length}/100"); // DEBUG!
        return historyData;
      }
    } catch (e) {
      print("💥 History Error: $e");
    }
    return [];
  }
}
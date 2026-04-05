import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import '../models/sensor_model.dart';
import '../models/history_model.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

import 'history_page.dart';
import 'air_quality_info_page.dart';
import 'about_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  SensorData? latest;
  SensorData? previousLatest;
  List<HistoryData> history = [];
  bool isAnalyzing = false;
  double daily = 25.0, weekly = 25.0, monthly = 25.0;
  int aqiIndex = 100;
  String roomStatus = "SCANNING";
  List<String> recentAlerts = ["Initializing...", "Analyzing air quality..."];

  // 🆕 MAX HISTORY 100 DATA (FIFO)
  static const int MAX_HISTORY = 100;

  // 🚀 SIGNAL TRACKER - INI YANG HILANG!
  DateTime? _lastHistoryUpdate;

  Timer? _dataTimer;
  int _currentIndex = 0;

  // 🎨 CLEAN MEDICAL THEME
  static const Color medicalPrimary = Color(0xFF1E40AF);
  static const Color medicalSecondary = Color(0xFF3B82F6);
  static const Color medicalSuccess = Color(0xFF10B981);
  static const Color medicalWarning = Color(0xFFEAB308);
  static const Color medicalDanger = Color(0xFFEF4444);
  static const Color medicalPurple = Color(0xFF8B5CF6);
  static const Color medicalGlass = Color(0x40FFFFFF);
  static const Color medicalGradientStart = Color(0xFF1E3A8A);
  static const Color medicalGradientEnd = Color(0xFF1E40AF);
  static const Color navActiveBg = Color(0x30FFFFFF);
  static const Color navInactiveIcon = Color(0xFFB0B0B0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
      _startBackgroundUpdates();
    });
  }

  @override
  void dispose() {
    _dataTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeData() async {
    await _loadData(force: true);
  }

  void _startBackgroundUpdates() {
    _dataTimer?.cancel();
    _dataTimer = Timer.periodic(Duration(seconds: 3), (timer) {  // 3 detik
      if (mounted) {
        _loadData(force: false);  // ✅ FULL LOAD (latest + history)
      }
    });
  }

  // 🆕 ULTRA FAST - HANYA LOAD LATEST (1 detik)
  Future<void> _loadLatestOnly() async {
    if (!mounted) return;

    try {
      print("⚡ [1s] Ultra-fast latest...");
      final newLatest = await ApiService.fetchLatest(forceRefresh: false);

      if (!mounted || newLatest == null || newLatest == latest) return;

      final statusChanged = newLatest.status != (latest?.status ?? 0);

      setState(() {
        previousLatest = latest;
        latest = newLatest;
        aqiIndex = (latest!.toJson()['aqi'] as int?) ?? 100;
        roomStatus = _getRoomStatus(latest!.status);
      });

      if (statusChanged && newLatest.status > 1) {
        _sendStatusNotification(newLatest.status);
      }

      print("⚡ [1s] Latest updated: ${newLatest.status}");
    } catch (e) {
      print('⚠️ [1s] Fast load error: $e');
    }
  }

  // 🚀 FIXED _loadData - DENGAN SIGNAL!
  Future<void> _loadData({bool force = false}) async {
    if (!mounted) return;

    try {
      print("🔄 [BG] Loading data... force: $force");

      final results = await Future.wait([
        ApiService.fetchLatest(forceRefresh: force),
        ApiService.fetchHistory(),  // ✅ Sekarang return 100!
      ]);

      final newLatest = results[0] as SensorData?;
      final newHistoryRaw = results[1] as List<HistoryData>? ?? [];

      if (!mounted || newLatest == null) return;

      print("📊 Raw history dari API: ${newHistoryRaw.length}");  // DEBUG!

      // 🆕 FIFO 100 - HARSH CLEANUP!
      List<HistoryData> cleanedHistory = List<HistoryData>.from(newHistoryRaw);
      if (cleanedHistory.length > MAX_HISTORY) {
        cleanedHistory = cleanedHistory.take(MAX_HISTORY).toList();
        print("🗑️ FIFO Cleanup: ${cleanedHistory.length}/$MAX_HISTORY");
      }

      // 🚀 CHECK APA PUN YANG BERUBAH
      final dataChanged = newLatest != latest ||
          cleanedHistory.length != history.length ||
          cleanedHistory.isNotEmpty;

      if (dataChanged) {
        // ✅ UPDATE SIGNAL - INI YANG BIKIN HistoryPage REFRESH!
        _lastHistoryUpdate = DateTime.now();

        setState(() {
          previousLatest = latest;
          latest = newLatest;
          history = cleanedHistory;
          daily = dailyAvg(cleanedHistory);
          weekly = weeklyAvg(cleanedHistory);
          monthly = monthlyAvg(cleanedHistory);
          aqiIndex = (latest!.toJson()['aqi'] as int?) ?? 100;
          roomStatus = _getRoomStatus(latest!.status);
          isAnalyzing = false;
        });
        print("✅ LIVE: History=${history.length} | Signal=${_lastHistoryUpdate?.second}");
        print("✅ [BG] DATA UPDATED! History: ${history.length} | Signal: ${_lastHistoryUpdate?.second ?? 0}");

        // Auto notification
        final currentStatus = latest?.status ?? 0;
        final newStatus = newLatest.status;
        final statusChanged = currentStatus != newStatus;

        if (statusChanged && mounted && newStatus > 1) {
          _sendStatusNotification(newStatus);
        }

        if (statusChanged && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _updateRecentAlertsSafely();
          });
        }
      }
    } catch (e) {
      print('⚠️ [BG] Load error: $e');
    }
  }

  void _sendStatusNotification(int status) {
    String title, body;
    switch (status) {
      case 2:
        title = "⚠️ WARNING - AeroSafe AI";
        body = "Kualitas udara WARNING. Tingkatkan ventilasi segera!";
        break;
      case 3:
        title = "🚨 CRITICAL - EMERGENCY!";
        body = "Kualitas udara KRITIS! Evakuasi ruangan SEKARANG!";
        break;
      default:
        return;
    }

    showNotification(title: title, body: body);
    print("🔔 Notification sent: $title");
  }

  void _updateRecentAlertsSafely() {
    if (!mounted || latest == null || previousLatest == null) return;

    final now = DateTime.now();
    final status = latest!.status;
    final prevStatus = previousLatest!.status;

    if (status != prevStatus && status > 0) {
      String alert;
      switch (status) {
        case 1: alert = "✅ PREMIUM AIR (${_formatTime(now)})"; break;
        case 2: alert = "⚠️ WARNING (${_formatTime(now)})"; break;
        case 3: alert = "🚨 CRITICAL (${_formatTime(now)})"; break;
        default: alert = "🔄 Updated (${_formatTime(now)})";
      }

      if (mounted) {
        setState(() {
          recentAlerts.insert(0, alert);
          if (recentAlerts.length > 5) recentAlerts.removeLast();
        });
      }
    }
  }

  String _formatTime(DateTime now) => "${now.hour}:${now.minute.toString().padLeft(2, '0')}";

  String _getRoomStatus(int status) {
    switch (status) {
      case 1: return "🟢 PREMIUM";
      case 2: return "🟡 WARNING";
      case 3: return "🔴 CRITICAL";
      default: return "🔄 SCANNING";
    }
  }

  void _onNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    print("🚀 Navigated to tab: $index");
  }

  @override
  Widget build(BuildContext context) {
    // 🚀 FULLY FIXED PAGES - SEMUA PARAMETER!
    final List<Widget> pages = [
      _buildHomeContent(),
      HistoryPage(
        history: history,
        updateSignal: _lastHistoryUpdate, // ✅ 1. History signal
      ),
      AirQualityInfoPage(),
      AboutPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // 🧪 TEST BUTTON - HAPUS NANTI
  Widget _buildTestButton() {
    return Positioned(
      bottom: 120,
      right: 20,
      child: FloatingActionButton(
        mini: true,
        backgroundColor: Colors.lime[400],
        onPressed: () {
          final testData = HistoryData(
            time: DateTime.now(),
            createdAt: DateTime.now().toIso8601String(),  // ✅ Real timestamp!
            suhu: 26.5 + (history.length % 10) * 0.1,     // Variasi data
            gas: 30 + (history.length % 5),
            kelembaban: 55 + (history.length % 3),
            debu: 20 + (history.length % 7),
            aiStatus: 1,
          );
          history.insert(0, testData);  // ✅ #1 = TERBARU!
          if (history.length > 100) history.removeLast();  // ✅ MAX 100!
          _lastHistoryUpdate = DateTime.now();
          setState(() {});
          print("🧪 TEST OK! Total: ${history.length}/100 | #1=${testData.createdAt}");
        },
        child: Icon(Icons.add, size: 20),
      ),
    );
  }


  Widget _buildHomeContent() {
    return Stack(  // ✅ Harus Stack untuk Positioned
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [medicalGradientStart, medicalGradientEnd, medicalPrimary.withOpacity(0.8), medicalSecondary.withOpacity(0.4)],
            ),
          ),
          child: RefreshIndicator(
            color: medicalSuccess,
            onRefresh: () => _loadData(force: true),
            child: ListView(
              padding: EdgeInsets.only(bottom: 150),  // ✅ Extra space untuk button
              children: [
                _buildHeader(),
                if (latest == null) _buildNoDataScreen() else ...[
                  _buildAiStatusHero(latest!.status),
                  SizedBox(height: 20),
                  _buildAQIHeroCard(),
                  SizedBox(height: 20),
                  _buildRoomStatusCard(latest!.status),
                  SizedBox(height: 20),
                  _buildEnhancedSensorGrid(),
                  SizedBox(height: 20),
                  _buildAlertHistory(),
                  SizedBox(height: 20),
                  _buildHospitalAnalytics(),
                  SizedBox(height: 20),
                  _buildComparativeChart(),
                  SizedBox(height: 30),
                ],
              ],
            ),
          ),
        ),
        // 🧪 TEST BUTTON - HAPUS SETELAH TEST
        if (history.length < 5) _buildTestButton(),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 50, 20, 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("🩺 AeroSafe AI",
                  style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      shadows: [Shadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 6)])),
              Text("Hospital Air Guardian v2.2",
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w500)),
            ],
          ),
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  showNotification(
                    title: "🔔 Test Notification",
                    body: "AeroSafe AI berfungsi normal!\nStatus: ${latest?.status ?? 0}",
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white30, width: 1.5)),
                  child: Icon(Icons.notifications_active, color: medicalSuccess, size: 24),
                ),
              ),
              if (recentAlerts.length > 1 && latest?.status == 3)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                        color: medicalDanger,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2)),
                  ),
                )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataScreen() {
    return Container(
      margin: EdgeInsets.all(40),
      padding: EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: medicalGlass,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white30, width: 1),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off, size: 64, color: Colors.white60),
          SizedBox(height: 16),
          Text("📡 Menunggu data sensor...",
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text("ESP32 akan mengirim data dalam 30 detik",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildAiStatusHero(int status) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      padding: EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [getStatusColor(status), getStatusColor(status).withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: getStatusColor(status).withOpacity(0.4), blurRadius: 25),
          BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8)),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        children: [
          if (isAnalyzing)
            SizedBox(
              width: 32, height: 32,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
            )
          else
            Icon(
              status == 1 ? Icons.check_circle :
              status == 2 ? Icons.warning_amber_rounded : Icons.dangerous,
              color: Colors.white,
              size: 52,
              shadows: [Shadow(color: Colors.black45, blurRadius: 12)],
            ),
          SizedBox(height: 16),
          Text(status == 0 ? "🤖 AI ANALYZING" : "🏥 AIR QUALITY",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.2,
              )),
          Text(status == 0 ? "Real-time processing..." : "LEVEL $status",
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.5,
              )),
          SizedBox(height: 12),
          Text(status == 0 ? "Processing sensor data..." : getDescription(status),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final List<Map<String, dynamic>> navItems = [
      {"icon": Icons.home, "label": "Home", "color": medicalSuccess},
      {"icon": Icons.analytics_outlined, "label": "History", "color": medicalSecondary},
      {"icon": Icons.air, "label": "AQI", "color": medicalWarning},
      {"icon": Icons.info_outline, "label": "About", "color": medicalPurple},
    ];

    return Container(
      margin: EdgeInsets.all(12),
      padding: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 25,
              offset: Offset(0, 10)
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(4, (index) {
          final item = navItems[index];
          final isActive = _currentIndex == index;

          return GestureDetector(
            onTap: () => _onNavTapped(index),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isActive
                    ? LinearGradient(
                    colors: [
                      (item["color"] as Color).withOpacity(0.3),
                      Colors.white.withOpacity(0.1)
                    ]
                )
                    : null,
                borderRadius: BorderRadius.circular(20),
                border: isActive
                    ? Border.all(
                    color: (item["color"] as Color).withOpacity(0.8),
                    width: 2
                )
                    : Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item["icon"] as IconData,
                    color: isActive
                        ? (item["color"] as Color)
                        : navInactiveIcon,
                    size: 26,
                    shadows: isActive
                        ? [Shadow(color: Colors.black38, blurRadius: 8)]
                        : null,
                  ),
                  SizedBox(height: 4),
                  Text(
                    item["label"] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive
                          ? (item["color"] as Color)
                          : navInactiveIcon,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Color getStatusColor(int status) {
    switch (status) {
      case 1: return medicalSuccess;
      case 2: return medicalWarning;
      case 3: return medicalDanger;
      default: return Colors.white60;
    }
  }

  String getDescription(int status) {
    switch (status) {
      case 1: return "✨ PREMIUM AIR\n100% Safe for Patients";
      case 2: return "⚡ WARNING\nVentilation Required";
      case 3: return "🚨 EMERGENCY!\nEvacuate IMMEDIATELY";
      default: return "🔄 Processing...";
    }
  }

  double dailyAvg(List<HistoryData> history) {
    if (history.isEmpty) return 25.0;
    final recent = history.take(24).toList();
    if (recent.isEmpty) return 25.0;
    try {
      return recent.map((h) => h.suhu ?? 25.0).reduce((a, b) => a + b) / recent.length;
    } catch (e) {
      return 25.0;
    }
  }

  double weeklyAvg(List<HistoryData> history) {
    if (history.isEmpty) return 25.0;
    final recent = history.take(168).toList();
    if (recent.isEmpty) return 25.0;
    try {
      return recent.map((h) => h.suhu ?? 25.0).reduce((a, b) => a + b) / recent.length;
    } catch (e) {
      return 25.0;
    }
  }

  double monthlyAvg(List<HistoryData> history) {
    if (history.isEmpty) return 25.0;
    try {
      return history.map((h) => h.suhu ?? 25.0).reduce((a, b) => a + b) / history.length;
    } catch (e) {
      return 25.0;
    }
  }

  Widget _buildAQIHeroCard() {
    final aqiColor = aqiIndex <= 50 ? medicalSuccess :
    aqiIndex <= 100 ? medicalWarning : medicalDanger;

    return Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        padding: EdgeInsets.all(28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [aqiColor, aqiColor.withOpacity(0.7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(color: aqiColor.withOpacity(0.3), blurRadius: 20),
            BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8)),
          ],
        ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              Icon(Icons.air, color: Colors.white, size: 48),
              SizedBox(height: 12),
              Text("AQI INDEX",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          Column(
            children: [
              Text("$aqiIndex",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 2)),
              Text(aqiIndex <= 50 ? "EXCELLENT" :
              aqiIndex <= 100 ? "GOOD" : "POOR",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoomStatusCard(int status) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: medicalGlass,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("🎯 ROOM STATUS",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: getStatusColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: getStatusColor(status).withOpacity(0.5)),
                ),
                child: Text(roomStatus,
                    style: GoogleFonts.poppins(
                      color: getStatusColor(status),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(getMedicalRecommendation(status),
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildEnhancedSensorGrid() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text("📊 SENSOR READINGS",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
          ),
          SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.1,
            children: [
              _buildDetailedSensorCard("🌡️ Suhu", "${latest?.suhu ?? 0}°C", "24-28°C", medicalSecondary),
              _buildDetailedSensorCard("💧 RH", "${latest?.kelembaban ?? 0}%", "40-60%", medicalSuccess),
              _buildDetailedSensorCard("☣️ Gas", "${latest?.gas ?? 0}ppm", "<50ppm", medicalWarning),
              _buildDetailedSensorCard("🌫️ Debu", "${latest?.debu ?? 0}μg/m³", "<35μg", medicalPurple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedSensorCard(String title, String value, String range, Color color) {
    final isNormal = _isInNormalRange(value, range);
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isNormal ? color.withOpacity(0.6) : medicalDanger.withOpacity(0.6),
            width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isNormal ? medicalSuccess : medicalDanger,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                  child: Text(title,
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis)),
            ],
          ),
          SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  shadows: [Shadow(
                      color: Colors.black45, blurRadius: 4, offset: Offset(0, 2))])
          ),
          SizedBox(height: 4),
          Text(range,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  bool _isInNormalRange(String value, String range) {
    try {
      final val = double.parse(value.replaceAll(RegExp(r'[°C%pm³]'), ''));
      final rangeParts = range.split('-');
      if (rangeParts.length == 2) {
        final min = double.parse(rangeParts[0].replaceAll(RegExp(r'[°C%pm³<]'), ''));
        final max = double.parse(rangeParts[1].replaceAll(RegExp(r'[°C%pm³]'), ''));
        return val >= min && val <= max;
      } else if (range.startsWith('<')) {
        final max = double.parse(range.replaceAll(RegExp(r'[<>pm³]'), ''));
        return val < max;
      }
    } catch (e) {}
    return true;
  }

  Widget _buildAlertHistory() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: medicalGlass,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("📋 RECENT ALERTS",
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 16),
          ...recentAlerts.take(4).map((alert) => Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: medicalWarning.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(alert,
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildHospitalAnalytics() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: medicalGlass,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("📊 HOSPITAL ANALYTICS",
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17, letterSpacing: 0.5)),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("Daily", "${daily.toStringAsFixed(1)}°C", medicalSuccess),
              _buildStatItem("Weekly", "${weekly.toStringAsFixed(1)}°C", medicalSecondary),
              _buildStatItem("Monthly", "${monthly.toStringAsFixed(1)}°C", medicalWarning),
              _buildStatItem("AQI", "$aqiIndex", aqiIndex <= 50 ? medicalSuccess : medicalDanger),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String val, Color color) {
    return Column(
      children: [
        Text(val,
            style: GoogleFonts.poppins(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                shadows: [Shadow(color: Colors.black26, blurRadius: 4)])
        ),
        SizedBox(height: 6),
        Text(label,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildComparativeChart() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: medicalGlass,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("📊 VS HOSPITAL STANDARD",
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 16),
          Container(
            height: 120,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: medicalSuccess.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Current", style: GoogleFonts.poppins(color: medicalSuccess, fontSize: 20, fontWeight: FontWeight.w800)),
                        Text("${(100 - aqiIndex/3).toStringAsFixed(0)}%", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Standard", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.w800)),
                        Text("98%", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getMedicalRecommendation(int status) {
    switch (status) {
      case 1: return "✅ Optimal conditions\nVentilation: Normal";
      case 2: return "⚠️ Increase ventilation\nCheck HEPA filters";
      case 3: return "🚨 EMERGENCY MODE\nEvacuate & ventilate NOW";
      default: return "🔄 Analyzing environment...";
    }
  }
}
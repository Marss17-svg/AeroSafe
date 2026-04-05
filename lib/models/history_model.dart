class HistoryData {
  final DateTime time;
  final String? createdAt;  // 🆕 RAW STRING dari JSON
  final double suhu;
  final double gas;
  final double kelembaban;
  final double debu;
  final int aiStatus;

  HistoryData({
    required this.time,
    this.createdAt,  // 🆕 Optional
    required this.suhu,
    required this.gas,
    required this.kelembaban,
    required this.debu,
    required this.aiStatus,
  });

  // 🔥 BULLETPROOF fromJson - INI YANG DIGANTI!
  factory HistoryData.fromJson(Map<String, dynamic> json) {
    print("🔍 [JSON RAW] created_at='${json['created_at']}' | field1='${json['field1']}' | field5='${json['field5']}'");

    return HistoryData(
      // ⭐ BULLETPROOF DATE PARSING - UTC Thingspeak
      time: _safeParseDate(json['created_at']),
      createdAt: json['created_at']?.toString(),  // ✅ Keep raw string
      suhu: _safeDoubleParse(json['field1']),
      kelembaban: _safeDoubleParse(json['field2']),
      gas: _safeDoubleParse(json['field3']),
      debu: _safeDoubleParse(json['field4']),
      aiStatus: _safeIntParse(json['field5']),
    );
  }

  // 🆕 HELPER FUNCTIONS - BULLETPROOF PARSING!
  static DateTime _safeParseDate(dynamic dateStr) {
    if (dateStr == null) return DateTime.now();
    try {
      final str = dateStr.toString().trim();
      if (str.isEmpty) return DateTime.now();
      return DateTime.parse(str);  // Thingspeak: "2026-04-03T07:09:48Z"
    } catch (e) {
      print("⚠️ Date parse error: $dateStr -> NOW");
      return DateTime.now();
    }
  }

  static double _safeDoubleParse(dynamic value) {
    if (value == null) return 0.0;
    try {
      final str = value.toString().trim();
      if (str.isEmpty || str == "null" || str == "nan" || str == "NaN") return 0.0;
      return double.parse(str);
    } catch (e) {
      print("⚠️ Double parse error: $value -> 0.0");
      return 0.0;
    }
  }

  static int _safeIntParse(dynamic value) {
    if (value == null) return 1;
    try {
      final str = value.toString().trim();
      if (str.isEmpty || str == "null" || str == "nan" || str == "NaN") return 1;
      return int.parse(str);
    } catch (e) {
      print("⚠️ Int parse error: $value -> 1");
      return 1;
    }
  }

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'createdAt': createdAt,
    'suhu': suhu,
    'gas': gas,
    'kelembaban': kelembaban,
    'debu': debu,
  };

  // 🆕 DEBUG STRING
  @override
  String toString() =>
      'HistoryData(time: ${time.toLocal()}, createdAt: $createdAt, '
          'suhu: ${suhu.toStringAsFixed(1)}, aiStatus: $aiStatus)';
}
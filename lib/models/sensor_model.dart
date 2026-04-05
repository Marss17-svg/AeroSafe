class SensorData {
  final double suhu;
  final double kelembaban;
  final double gas;
  final double debu;
  final int status;
  final String? timestamp;
  final int? entryId;

  SensorData({
    required this.suhu,
    required this.kelembaban,
    required this.gas,
    required this.debu,
    required this.status,
    this.timestamp,
    this.entryId,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    print("🔍 [RAW] field1='${json['field1']}', field5='${json['field5']}'");

    final suhu = double.tryParse(json['field1']?.toString() ?? "0") ?? 0.0;
    final kelembaban = double.tryParse(json['field2']?.toString() ?? "0") ?? 0.0;
    final gas = double.tryParse(json['field3']?.toString() ?? "0") ?? 0.0;
    final debu = double.tryParse(json['field4']?.toString() ?? "0") ?? 0.0;

    // ⭐ PYTHON AI STATUS PRIORITY #1
    int status = 0;
    final field5Raw = json['field5'];
    if (field5Raw != null) {
      final field5Str = field5Raw.toString().trim();
      if (field5Str.isNotEmpty && field5Str != "null" && field5Str != "nan") {
        status = int.tryParse(field5Str) ?? 0;
        print("✅ [PYTHON AI] Status field5: $status");
      }
    }

    // ⭐ Fallback jika field5 kosong
    if (status == 0) {
      status = _calculateStatus(suhu, kelembaban, gas, debu);
      print("🧮 [FALLBACK] Calculated status: $status");
    }

    return SensorData(
      suhu: suhu.clamp(0, 100),
      kelembaban: kelembaban.clamp(0, 100),
      gas: gas.clamp(0, 1000),
      debu: debu.clamp(0, 1000),
      status: status.clamp(0, 3),
      timestamp: json['created_at'],
      entryId: int.tryParse(json['id']?.toString() ?? "0"),
    );
  }

  static int _calculateStatus(double suhu, double rh, double gas, double debu) {
    int issues = 0;
    if (suhu < 24 || suhu > 28) issues++;
    if (rh < 40 || rh > 60) issues++;
    if (gas >= 50) issues++;
    if (debu >= 35) issues++;
    return issues == 0 ? 1 : issues <= 2 ? 2 : 3;
  }

  int getAQI() {
    final suhuScore = (suhu >= 24 && suhu <= 28) ? 0 : ((suhu < 24 ? 24-suhu : suhu-28) * 10);
    final rhScore = (kelembaban >= 40 && kelembaban <= 60) ? 0 : ((kelembaban < 40 ? 40-kelembaban : kelembaban-60) * 5);
    final gasScore = gas > 50 ? (gas / 50 * 30) : 0;
    final debuScore = debu > 35 ? (debu / 35 * 40) : 0;
    return (suhuScore + rhScore + gasScore + debuScore).round().clamp(0, 300);
  }

  Map<String, dynamic> toJson() => {
    'suhu': suhu, 'kelembaban': kelembaban, 'gas': gas, 'debu': debu,
    'status': status, 'aqi': getAQI(), 'timestamp': timestamp,
  };

  @override
  String toString() =>
      'Suhu:${suhu.toStringAsFixed(1)}°C | RH:${kelembaban.toStringAsFixed(1)}% | Gas:${gas.toStringAsFixed(0)}ppm | Debu:${debu.toStringAsFixed(0)}μg | Status:$status';

  bool get isSafe => status == 1;
  bool get isWarning => status == 2;
  bool get isCritical => status == 3;
}
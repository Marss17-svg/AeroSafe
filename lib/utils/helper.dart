import '../models/history_model.dart';

double average(List<double> values) {
  if (values.isEmpty) return 0;
  return values.reduce((a, b) => a + b) / values.length;
}

// GANTI helper functions yang bermasalah
double dailyAvg(List<HistoryData> history) {
  if (history.isEmpty) return 25.0;
  final recent = history.take(24).where((h) => h.suhu.isFinite).toList();
  if (recent.isEmpty) return 25.0;
  return recent.map((h) => h.suhu).reduce((a, b) => a + b) / recent.length;
}

double weeklyAvg(List<HistoryData> history) {
  if (history.isEmpty) return 25.0;
  final recent = history.take(168).where((h) => h.suhu.isFinite).toList();
  if (recent.isEmpty) return 25.0;
  return recent.map((h) => h.suhu).reduce((a, b) => a + b) / recent.length;
}

double monthlyAvg(List<HistoryData> history) {
  if (history.isEmpty) return 25.0;
  final valid = history.where((h) => h.suhu.isFinite).toList();
  if (valid.isEmpty) return 25.0;
  return valid.map((h) => h.suhu).reduce((a, b) => a + b) / valid.length;
}
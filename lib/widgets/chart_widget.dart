import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/history_model.dart';
import 'package:google_fonts/google_fonts.dart';

class ChartWidget extends StatelessWidget {
  final List<HistoryData> data;

  const ChartWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Center(
        child: Text("No data", style: GoogleFonts.poppins(color: Colors.white70)),
      );
    }

    return LineChart(
      LineChartData(
        lineBarsData: [
          // 🟢 SUHU
          LineChartBarData(
            spots: _getSpots(data, (d) => d.suhu, 15, 45),
            isCurved: true,
            color: Colors.cyan,
            barWidth: 3,
            belowBarData: BarAreaData(show: false),
          ),
          // 💧 RH
          LineChartBarData(
            spots: _getSpots(data, (d) => d.kelembaban, 10, 100),
            isCurved: true,
            color: Colors.green,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
          ),
          // ☣️ GAS
          LineChartBarData(
            spots: _getSpots(data, (d) => d.gas, 0, 200),
            isCurved: true,
            color: Colors.orange,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
          ),
          // 🌫️ DEBU
          LineChartBarData(
            spots: _getSpots(data, (d) => d.debu, 0, 150),
            isCurved: true,
            color: Colors.purple,
            barWidth: 2,
            belowBarData: BarAreaData(show: false),
          ),
        ],
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
      ),
    );
  }

  List<FlSpot> _getSpots(List<HistoryData> data, double Function(HistoryData) getValue, double min, double max) {
    return data
        .asMap()
        .entries
        .where((e) {
      final val = getValue(e.value);
      return val.isFinite && val >= min && val <= max;
    })
        .take(50)
        .map((e) => FlSpot(e.key.toDouble(), getValue(e.value)))
        .toList();
  }
}
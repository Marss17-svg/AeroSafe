import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import '../models/history_model.dart';
import '../widgets/chart_widget.dart';

class HistoryPage extends StatefulWidget {
  final List<HistoryData> history;
  final DateTime? updateSignal;  // 🆕 SIGNAL dari HomePage
  const HistoryPage({Key? key, required this.history, this.updateSignal}) : super(key: key);

  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  bool showList = false;
  int currentPage = 0;
  static const int ITEMS_PER_PAGE = 20;
  Timer? _liveTimer;
  DateTime _lastUpdate = DateTime.now();
  int _lastHistoryLength = 0;  // 🆕 TRACK CHANGES
  int _lastUpdateSignal = 0;   // 🆕 SIGNAL TRACKER
  int _lastValidPage = 0;
  DateTime? _lastPageChange;

  // 🆕 SMART NAVIGATION
  void _goToPage(int newPage) {
    final totalPages = _getTotalPages();
    if (newPage >= 0 && newPage < totalPages) {
      _lastValidPage = newPage;
      _lastPageChange = DateTime.now();
      setState(() => currentPage = newPage);
      print("➡️ NAV: Page ${newPage + 1}/$totalPages | Items ${_getCurrentPageCount()}");
    }
  }

  // 🆕 GET CURRENT PAGE DATA COUNT
  int _getCurrentPageCount() {
    return currentPageData.length;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lastHistoryLength = widget.history.length;
      _checkHistoryUpdate();  // 🆕 FORCE INIT
    });
    _startLiveUpdates();
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }

  void _startLiveUpdates() {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        _checkHistoryUpdate();  // 🆕 CHECK EVERY SECOND
        setState(() {
          _lastUpdate = DateTime.now();
        });
      }
    });
  }

  // 🆕 SUPER FORCE UPDATE DETECTOR
  // 🆕 SMART UPDATE - TIDAK RESET PAGE!
  void _checkHistoryUpdate() {
    final currentLength = widget.history.length;
    final currentSignal = widget.updateSignal?.millisecondsSinceEpoch ?? 0;

    // TRIGGER jika ada perubahan
    if (currentLength != _lastHistoryLength || currentSignal != _lastUpdateSignal) {
      _lastHistoryLength = currentLength;
      _lastUpdateSignal = currentSignal;

      if (mounted) {
        setState(() {
          // 🔥 SMART PAGE: Hanya reset kalau page invalid
          final newTotalPages = _getTotalPages();
          final maxPage = newTotalPages - 1;

          if (currentPage > maxPage) {
            currentPage = math.max(0, maxPage - 1);  // Pindah ke page terakhir valid
            print("📄 SMART RESET: Page ${currentPage + 1}/$newTotalPages");
          }

          _lastUpdate = DateTime.now();
        });
        print("🔥 LIVE UPDATE: ${currentLength} items | Page ${(currentPage + 1).clamp(1, 999)}/${_getTotalPages()}");
      }
    }
  }

  @override
  void didUpdateWidget(HistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _checkHistoryUpdate();  // 🆕 INSTANT CHECK
  }

  // 🆕 BULLETPROOF TOTAL PAGES
  int _getTotalPages() {
    final length = widget.history.length;
    if (length <= 0) return 1;
    return (length / ITEMS_PER_PAGE).ceil();
  }

  // 🆕 BULLETPROOF CURRENT PAGE DATA
  List<HistoryData> get currentPageData {
    final length = widget.history.length;
    if (length == 0) return [];

    // 🆕 CLAMP HARSH - Pastikan tidak keluar batas
    final maxPage = _getTotalPages() - 1;
    final safePage = currentPage.clamp(0, maxPage);

    final start = safePage * ITEMS_PER_PAGE;
    final end = math.min(start + ITEMS_PER_PAGE, length);

    print("🔍 DEBUG: Page=$safePage, TotalPages=${_getTotalPages()}, Start=$start, End=$end, Length=$length");

    return widget.history.sublist(start.clamp(0, length), end);
  }

  int get totalPages => _getTotalPages();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF1E40AF)],
        ),
      ),
      child: Column(
        children: [
          _buildLiveHeader(),
          Expanded(
            child: showList ? _buildPaginatedList() : _buildTrendCards(),
          ),
          _buildToggleButton(),
          if (showList) _buildPaginationControls(),
        ],
      ),
    );
  }

  // 🆕 UPDATE HEADER - Tampilkan FIFO Info + DEBUG
  Widget _buildLiveHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showList
                    ? "📋 HISTORY FIFO (100 MAX) - #1 TERBARU"  // ✅ 100 MAX!
                    : "📈 SENSOR TRENDS (100 Latest)",
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  shadows: [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4)],
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Page ${(currentPage + 1).clamp(1, 999)} / ${totalPages.clamp(1, 999)} | "
                    "Data: ${widget.history.length} | "
                    "Live ${_formatLiveTime(_lastUpdate)}",
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 8,
                      height: 8,
                      child: TweenAnimationBuilder(
                        duration: Duration(seconds: 2),
                        tween: Tween(begin: 0.0, end: 1.0),
                        builder: (context, value, child) => Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: Colors.limeAccent, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text("LIVE", style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatLiveTime(DateTime time) {
    try {
      return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}";
    } catch (e) {
      return "00:00:00";
    }
  }

  // 🆕 FULL REPLACED - FIFO 30 Data + JAM AKURAT!
  Widget _buildPaginatedList() {
    if (widget.history.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: currentPageData.length,
      itemBuilder: (context, index) {
        final h = currentPageData[index];

        // 🆕 FIFO INDEX: #1 = TERBARU, #30 = TERLAMA
        final displayIndex = (currentPage * ITEMS_PER_PAGE) + index + 1;  // 🆕 GLOBAL INDEX!
        final isRecent = displayIndex <= 5;  // #1-5 = highlight

        // 🆕 JAM AKURAT - Multiple format fallback
        String timeStr = _getAccurateTime(h);

        // 🆕 VALUES SAFE
        final suhu = h.suhu?.toStringAsFixed(1) ?? "0.0";
        final gas = h.gas?.toStringAsFixed(0) ?? "0";
        final rh = h.kelembaban?.toStringAsFixed(1) ?? "0.0";
        final debu = h.debu?.toStringAsFixed(0) ?? "0";

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: isRecent
                ? LinearGradient(colors: [Colors.limeAccent.withOpacity(0.4), Colors.transparent])
                : LinearGradient(colors: [Colors.white.withOpacity(0.15), Colors.transparent]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isRecent ? Colors.limeAccent.withOpacity(0.6) : Colors.white.withOpacity(0.2)),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))],
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(20),
            leading: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.limeAccent, Colors.green]),
                shape: BoxShape.circle,
              ),
              child: Text(
                "#$displayIndex",  // 🆕 GLOBAL #1 = TERBARU!
                style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
            title: Row(
              children: [
                Icon(Icons.thermostat, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text("$suhu°C", style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text("Gas: $gas ppm | RH: $rh%", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                SizedBox(height: 2),
                Text("Debu: $debu μg/m³", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                SizedBox(height: 6),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isRecent ? Colors.limeAccent.withOpacity(0.4) : Colors.cyan.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isRecent ? Colors.limeAccent : Colors.cyanAccent),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time_filled, size: 16, color: Colors.black87),
                      SizedBox(width: 6),
                      Text(timeStr, style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
            trailing: isRecent
                ? Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.lime[300], shape: BoxShape.circle),
              child: Icon(Icons.trending_up, color: Colors.green[800], size: 18),
            )
                : null,
          ),
        );
      },
    );
  }

  // 🆕 JAM AKURAT - Multiple fallback
  // 🆕 JAM AKURAT - PRIORITY: createdAt RAW STRING!
  // 🆕 JAM WIB HARDCODE +7 JAM!
  String _getAccurateTime(HistoryData h) {
    try {
      // ⭐ PRIORITY #1: createdAt RAW (Thingspeak UTC)
      if (h.createdAt != null && h.createdAt!.isNotEmpty) {
        final utcTime = DateTime.tryParse(h.createdAt!);
        if (utcTime != null) {
          final wibTime = utcTime.add(Duration(hours: 7));  // 🔥 WIB +7
          return _formatTime(wibTime);
        }
      }

      // ⭐ PRIORITY #2: time field (parsed)
      if (h.time != null) {
        final wibTime = h.time!.add(Duration(hours: 7));  // 🔥 WIB +7
        return _formatTime(wibTime);
      }

      // 🚨 ULTIMATE FALLBACK - JARANG BANGET!
      return _formatTime(DateTime.now());

    } catch (e) {
      print("⚠️ Time error: $e");
      return _formatTime(DateTime.now());
    }
  }
  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:"
        "${time.minute.toString().padLeft(2, '0')}:"
        "${time.second.toString().padLeft(2, '0')} ";
        "${time.day}/${time.month}";
  }
  // 🆕 BULLETPROOF PAGINATION CONTROLS - FULLY FIXED!
  // 🆕 BULLETPROOF PAGINATION - SMART NAV!
  Widget _buildPaginationControls() {
    final total = _getTotalPages();
    if (total <= 1) return SizedBox.shrink();

    final isFirstPage = currentPage == 0;
    final isLastPage = currentPage >= (total - 1);

    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 🆕 PREV BUTTON - SMART NAV!
          GestureDetector(
            onTap: () {
              if (!isFirstPage) {
                _goToPage(currentPage - 1);  // ✅ SMART NAV!
              }
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: !isFirstPage ? Colors.cyan.withOpacity(0.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: !isFirstPage ? Colors.cyan : Colors.white38,
                  width: !isFirstPage ? 2 : 1,
                ),
              ),
              child: Icon(
                Icons.chevron_left,
                color: !isFirstPage ? Colors.white : Colors.white38,
                size: 24,
              ),
            ),
          ),

          // 🆕 PAGE INFO
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.cyanAccent, width: 1.5),
            ),
            child: Text(
              "${(currentPage + 1).toString().padLeft(2, '0')} / ${total.toString().padLeft(2, '0')}",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                shadows: [Shadow(color: Colors.black54, offset: Offset(0, 2), blurRadius: 4)],
              ),
            ),
          ),

          // 🆕 NEXT BUTTON - SMART NAV!
          GestureDetector(
            onTap: () {
              if (!isLastPage) {
                _goToPage(currentPage + 1);  // ✅ SMART NAV!
              }
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: !isLastPage ? Colors.cyan.withOpacity(0.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: !isLastPage ? Colors.cyan : Colors.white38,
                  width: !isLastPage ? 2 : 1,
                ),
              ),
              child: Icon(
                Icons.chevron_right,
                color: !isLastPage ? Colors.white : Colors.white38,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCards() {
    final recent50 = widget.history.take(50).toList();
    if (recent50.isEmpty) return _buildEmptyState();

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        Container(
          height: 280,
          margin: EdgeInsets.only(bottom: 24),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Colors.cyan.withOpacity(0.3),
              Colors.purple.withOpacity(0.2)
            ]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("📊 ALL SENSORS (30 Latest)",
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              SizedBox(height: 16),
              Expanded(child: ChartWidget(data: recent50)),
            ],
          ),
        ),
        _buildTrendCardSafe(recent50, "🌡️ Suhu", (d) => d.suhu ?? 0, 24, 28, Colors.cyan),
        SizedBox(height: 20),
        _buildTrendCardSafe(recent50, "💧 RH", (d) => d.kelembaban ?? 0, 40, 60, Colors.green),
        SizedBox(height: 20),
        _buildTrendCardSafe(recent50, "☣️ Gas", (d) => d.gas ?? 0, 0, 50, Colors.orange),
        SizedBox(height: 20),
        _buildTrendCardSafe(recent50, "🌫️ Debu", (d) => d.debu ?? 0, 0, 35, Colors.purple),
      ],
    );
  }

  Widget _buildTrendCardSafe(List<HistoryData> data, String title, double Function(HistoryData) getValue, double minNormal, double maxNormal, Color color) {
    final values = data
        .where((d) => getValue(d) != null && getValue(d) > 0)
        .map(getValue)
        .toList();
    final avg = values.isNotEmpty ? values.reduce((a, b) => a + b) / values.length : 0.0;
    final minVal = values.isNotEmpty ? values.reduce((a, b) => a < b ? a : b) : 0.0;
    final maxVal = values.isNotEmpty ? values.reduce((a, b) => a > b ? a : b) : 0.0;
    final isNormal = avg >= minNormal && avg <= maxNormal;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.25), Colors.transparent]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isNormal ? Colors.green.withOpacity(0.4) : Colors.red.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isNormal ? Colors.green : Colors.red),
                ),
                child: Text(isNormal ? "NORMAL" : "ABNORMAL",
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _buildStatChip("MIN", "${minVal.toStringAsFixed(1)}", Colors.white70),
            _buildStatChip("AVG", "${avg.toStringAsFixed(1)}", Colors.white),
            _buildStatChip("MAX", "${maxVal.toStringAsFixed(1)}", Colors.white70),
          ]),
          SizedBox(height: 24),
          _buildSparklineSafe(data, getValue),
        ],
      ),
    );
  }

  Widget _buildToggleButton() {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => showList = false),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: !showList ? Colors.cyan.withOpacity(0.4) : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.trending_up, color: Colors.white),
                  SizedBox(width: 8),
                  Text("Grafik", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => showList = true),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: showList ? Colors.white.withOpacity(0.4) : Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.list, color: Colors.white),
                  SizedBox(width: 8),
                  Text("List", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.analytics_outlined, size: 80, color: Colors.white60),
        SizedBox(height: 24),
        Text("📊 Tunggu data sensor", style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        SizedBox(height: 12),
        Text("ESP32 akan kirim data otomatis", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15)),
      ]),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Column(children: [
      Text(value, style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
      SizedBox(height: 6),
      Text(label, style: GoogleFonts.poppins(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    ]);
  }

  Widget _buildSparklineSafe(List<HistoryData> data, double Function(HistoryData) getValue) {
    final values = data.map(getValue).where((v) => v > 0).toList();
    if (values.isEmpty) {
      return Container(
          height: 50,
          child: Center(child: Text("--", style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16)))
      );
    }
    return Container(height: 50, child: CustomPaint(painter: SparklinePainter(values)));
  }
}

// 🆕 BULLETPROOF SPARKLINE PAINTER
class SparklinePainter extends CustomPainter {
  final List<double> values;

  SparklinePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || values.length < 2) {
      // 🆕 Draw flat line for empty data
      final paint = Paint()
        ..color = Colors.cyanAccent.withOpacity(0.5)
        ..strokeWidth = 2;
      canvas.drawLine(
          Offset(0, size.height * 0.8),
          Offset(size.width, size.height * 0.8),
          paint
      );
      return;
    }

    final paint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final rangeY = maxY > minY ? maxY - minY : 1.0; // 🆕 Prevent division by zero

    for (int i = 0; i < values.length - 1; i++) {
      final x1 = (i / (values.length - 1)) * size.width;
      final y1 = size.height * 0.8 - ((values[i] - minY) / rangeY) * size.height * 0.6;

      final x2 = ((i + 1) / (values.length - 1)) * size.width;
      final y2 = size.height * 0.8 - ((values[i + 1] - minY) / rangeY) * size.height * 0.6;

      if (i == 0) path.moveTo(x1, y1);
      path.lineTo(x2, y2);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
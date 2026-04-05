import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AirQualityInfoPage extends StatelessWidget {
  const AirQualityInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 5.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E3A8A), Color(0xFF1E40AF), Color(0xFF1E1B4B), Color(0xFF111827)],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                SizedBox(height: 14.0),

                // 🔥 SENSOR GRID
                _sectionTitle("📊 SENSOR YANG DIPANTAU"),
                SizedBox(height: 6.0),
                _buildSensorGrid(),

                // 🆕🏥 HOSPITAL STANDARDS - MEDICAL PROOF!
                SizedBox(height: 14.0),
                _sectionTitle("🏥 STANDAR RUMAH SAKIT"),
                SizedBox(height: 6.0),
                _buildHospitalStandards(),

                // 🔥 PREMIUM AI SCALE
                SizedBox(height: 14.0),
                _sectionTitle("🎯 SKALA PREMIUM AI"),
                SizedBox(height: 6.0),
                _buildAqiList(),

                // 📈 DETAILED RANGES
                SizedBox(height: 14.0),
                _sectionTitle("📈 RENTANG DETAIL"),
                SizedBox(height: 6.0),
                _buildRangeList(),

                // 🚨 ACTIONS
                SizedBox(height: 14.0),
                _sectionTitle("🚨 LANGKAH PENANGANAN"),
                SizedBox(height: 6.0),
                _buildActionList(),

                // 🏥 HEALTH IMPACTS
                SizedBox(height: 14.0),
                _sectionTitle("🏥 DAMPAK KESEHATAN"),
                SizedBox(height: 6.0),
                _buildHealthList(),

                // 💡 TIPS
                SizedBox(height: 14.0),
                _buildQuickTips(),
                SizedBox(height: bottomPadding),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SizedBox(height: MediaQuery.of(context).padding.bottom * 0.3),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(children: [
      Container(
        width: 52.0,
        height: 52.0,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8.0, offset: Offset(0, 3.0))],
        ),
        child: Icon(Icons.air, color: Colors.white, size: 26.0),
      ),
      SizedBox(width: 10.0),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Medical Air Guide", style: GoogleFonts.poppins(fontSize: 20.0, fontWeight: FontWeight.w800, color: Colors.white, height: 1.05, shadows: [Shadow(color: Colors.black45, offset: Offset(0, 1.2), blurRadius: 2.5)])),
        SizedBox(height: 2.0),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          decoration: BoxDecoration(color: Colors.cyan.withOpacity(0.18), borderRadius: BorderRadius.circular(16.0), border: Border.all(color: Colors.cyanAccent.withOpacity(0.35), width: 0.7)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.medical_services, color: Colors.white, size: 12.0),
            SizedBox(width: 4.0),
            Text("🏥 Hospital Standards", style: GoogleFonts.poppins(color: Colors.white, fontSize: 11.0, fontWeight: FontWeight.w600)),
          ]),
        ),
      ])),
    ]);
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: GoogleFonts.poppins(fontSize: 17.0, fontWeight: FontWeight.w800, color: Colors.white, height: 1.1, shadows: [Shadow(color: Colors.black26, offset: Offset(0, 1.2), blurRadius: 2.5)]));
  }

  // 🔥 SENSOR GRID (FIXED)
  Widget _buildSensorGrid() {
    final List<List<String>> sensors = [
      ["🌡️", "Suhu", "24-28°C", "SNI Optimal"],
      ["💧", "RH", "40-60%", "Kemenkes Ideal"],
      ["☣️", "CO₂", "0-50ppm", "Early Warning"],
      ["🌫️", "PM2.5", "0-35μg", "WHO Bersih"],
    ];

    return GridView.builder(
      itemCount: sensors.length,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 5.0,
        crossAxisSpacing: 5.0,
        childAspectRatio: 1.08,
        mainAxisExtent: 70.0,
      ),
      itemBuilder: (context, i) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(9.0),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 0.6),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8.0, offset: Offset(0, 3.0))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(sensors[i][0], style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, height: 1.0)),
              SizedBox(height: 0.3),
              FittedBox(child: Text(sensors[i][1], style: GoogleFonts.poppins(color: Colors.white, fontSize: 11.0, fontWeight: FontWeight.w700, height: 1.0))),
              SizedBox(height: 0.2),
              FittedBox(child: Text(sensors[i][2], style: GoogleFonts.poppins(color: Color(0xFF22D3EE), fontSize: 10.5, fontWeight: FontWeight.w800, height: 1.0))),
              SizedBox(height: 0.2),
              FittedBox(child: Text(sensors[i][3], style: GoogleFonts.poppins(color: Colors.white70, fontSize: 8.0, height: 1.0), textAlign: TextAlign.center)),
            ],
          ),
        );
      },
    );
  }

  // 🆕🏥 HOSPITAL STANDARDS SECTION (FIXED)
  Widget _buildHospitalStandards() {
    final List<List<dynamic>> standards = [
      // 🇮🇩 INDONESIA
      ["SNI 03-6572-2001", "🇮🇩", "Suhu 24-28°C\nRH 40-60%\nDebu <50μg/m³", Colors.green.shade500],
      ["Permenkes 1204/2004", "🇮🇩", "CO₂ <1000ppm\nVentilasi 6x/jam", Colors.blue.shade500],
      ["Kemenkes RS Guide", "🇮🇩", "Rawat Inap\nSuhu 23-27°C", Colors.indigo.shade500],

      // 🌍 INTERNATIONAL
      ["WHO IAQ 2021", "🌍", "PM2.5 <25μg/m³\nRH 30-70%", Colors.cyan.shade500],
      ["ASHRAE 55-2023", "🌍", "Thermal Comfort\n23-26°C Optimal", Colors.purple.shade500],
    ];

    return Column(
      children: List.generate(standards.length, (index) {
        final data = standards[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 6.0),
          child: _glassCard(
            padding: 12.0,
            child: Row(children: [
              // Flag Container
              Container(
                width: 44.0,
                height: 44.0,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [data[3] as Color, (data[3] as Color).withOpacity(0.6)]),
                  borderRadius: BorderRadius.circular(12.0),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6.0)],
                ),
                child: Center(child: Text(data[1] as String, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.0, fontWeight: FontWeight.w900))),
              ),
              SizedBox(width: 12.0),

              // Content
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data[0] as String, style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.w800)),
                  SizedBox(height: 2.0),
                  Text(data[2] as String, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11.0, height: 1.3)),
                ],
              )),

              // Verified Badge
              Container(
                padding: EdgeInsets.all(4.0),
                decoration: BoxDecoration(color: Colors.green.shade400, shape: BoxShape.circle),
                child: Icon(Icons.verified, color: Colors.white, size: 16.0),
              ),
            ]),
          ),
        );
      }),
    );
  }

  Widget _glassCard({required Widget child, double padding = 9.0}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 0.6),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8.0, offset: Offset(0, 3.0))],
      ),
      child: child,
    );
  }

  // 🔥 PREMIUM AI SCALE (FIXED)
  Widget _buildAqiList() {
    final List<List<String>> aqiData = [
      ["🟢", "PREMIUM", "0 Issues", "✅ SNI/WHO Full Compliance\nSemua pasien aman 100%"],
      ["🟡", "WARNING", "1 Issue", "⚠️ 1 parameter melebihi\nMonitor + ventilasi"],
      ["🔴", "CRITICAL", "2+ Issues", "🚨 Immediate action\nEvakuasi jika perlu"],
    ];

    return Column(children: List.generate(aqiData.length, (index) {
      final data = aqiData[index];
      return Padding(padding: EdgeInsets.only(bottom: 5.0), child: _glassCard(child: Row(children: [
        Container(width: 36.0, height: 36.0, decoration: BoxDecoration(color: _getAqiColor(index), shape: BoxShape.circle), child: Text(data[0], style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w900, color: Colors.white))),
        SizedBox(width: 9.0),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data[1], style: GoogleFonts.poppins(color: Colors.white, fontSize: 12.0, fontWeight: FontWeight.w700)),
          SizedBox(height: 0.5),
          Text(data[2], style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.0, fontWeight: FontWeight.w800)),
          Text(data[3], style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10.0, height: 1.15)),
        ])),
      ])));
    }));
  }

  // 🔥 RANGE DETAIL (FIXED)
  Widget _buildRangeList() {
    final List<List<String>> rangeData = [
      ["🌡️", "Suhu", "24-28°C", "SNI 03-6572\n<20°C: Dingin Berlebih"],
      ["💧", "RH", "40-60%", "Kemenkes RI\n<30%: Kering >70%: Lembab"],
      ["☣️", "CO₂", "<80ppm", "Early Warning\nPermenkes: <1000ppm"],
      ["🌫️", "PM2.5", "<35μg", "WHO:<25μg SNI:<50μg"],
    ];

    return Column(children: List.generate(rangeData.length, (index) {
      final data = rangeData[index];
      return Padding(padding: EdgeInsets.only(bottom: 5.0), child: _glassCard(child: Row(children: [
        Text(data[0], style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.w800)),
        SizedBox(width: 9.0),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data[1], style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11.0)),
          SizedBox(height: 0.5),
          Text(data[2], style: GoogleFonts.poppins(color: Color(0xFF22D3EE), fontSize: 14.0, fontWeight: FontWeight.w900)),
          SizedBox(height: 2.0),
          Text(data[3], style: GoogleFonts.poppins(color: Colors.white70, fontSize: 9.5, height: 1.15)),
        ])),
      ])));
    }));
  }

  // 🔥 REST OF METHODS (FIXED)
  Widget _buildActionList() {
    final List<List<dynamic>> actionData = [
      ["✅ PREMIUM", "Aktivitas normal", Icons.check_circle_outline],
      ["⚠️ WARNING", "Buka jendela + AC", Icons.air_outlined],
      ["🚨 CRITICAL", "HEPA + Masker N95", Icons.cleaning_services_outlined],
      ["🚨🚨 EVAC", "Evakuasi medis", Icons.local_hospital_outlined],
    ];

    return Column(children: List.generate(actionData.length, (index) {
      final data = actionData[index];
      return Padding(padding: EdgeInsets.only(bottom: 5.0), child: _glassCard(child: Row(children: [
        Container(width: 40.0, height: 40.0, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)]), shape: BoxShape.circle), child: Icon(data[2] as IconData, color: Colors.black87, size: 20.0)),
        SizedBox(width: 9.0),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data[0] as String, style: GoogleFonts.poppins(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.w800)),
          SizedBox(height: 0.5),
          Text(data[1] as String, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11.0)),
        ])),
      ])));
    }));
  }

  Widget _buildHealthList() {
    final List<List<dynamic>> healthData = [
      ["Asma & PPOK", "Batuk → Sesak", Icons.sick_outlined],
      ["Jantung", "Aritmia → Serangan", Icons.favorite_border_outlined],
      ["Anak & Lansia", "Infeksi Berat", Icons.child_care_outlined],
    ];

    return Column(children: List.generate(healthData.length, (index) {
      final data = healthData[index];
      return Padding(padding: EdgeInsets.only(bottom: 5.0), child: _glassCard(child: Row(children: [
        Container(width: 44.0, height: 44.0, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFDC2626)]), shape: BoxShape.circle), child: Icon(data[2] as IconData, color: Colors.white, size: 22.0)),
        SizedBox(width: 9.0),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data[0] as String, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.0, fontWeight: FontWeight.w800)),
          SizedBox(height: 0.5),
          Text(data[1] as String, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10.5, height: 1.15)),
        ])),
      ])));
    }));
  }

  Widget _buildQuickTips() {
    return _glassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
    Container(width: 24.0, height: 24.0, decoration: BoxDecoration(color: Color(0xFFF59E0B), shape: BoxShape.circle), child: Icon(Icons.lightbulb_outline, color: Colors.white, size: 14.0)),
        SizedBox(width: 7.0),
        Text("Tips RS", style: GoogleFonts.poppins(color: Color(0xFFF59E0B), fontSize: 14, fontWeight: FontWeight.w800)),
    ]),
      SizedBox(height: 8.0),
      _buildTip(Icons.cleaning_services_outlined, "Ganti filter HEPA 3 bulan"),
      _buildTip(Icons.air_outlined, "Ventilasi 6x/jam (Permenkes)"),
      _buildTip(Icons.eco_outlined, "Tanaman indoor 1/10m²"),
      _buildTip(Icons.security_outlined, "N95 ready untuk staff"),
    ]));
  }

  Widget _buildTip(IconData icon, String text) {
    return Padding(padding: EdgeInsets.only(bottom: 3.0), child: Row(children: [
      Icon(icon, color: Color(0xFFF59E0B), size: 15.0),
      SizedBox(width: 7.0),
      Expanded(child: Text(text, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11.0))),
    ]));
  }

  Color _getAqiColor(int index) {
    switch (index) {
      case 0: return Colors.green.shade400!;
      case 1: return Colors.orange.shade400!;
      case 2: return Colors.red.shade500!;
      default: return Colors.grey.shade400!;
    }
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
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
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 40.0),
                _buildHeaderIcon(),
                SizedBox(height: 24.0),
                _buildTitle(),
                SizedBox(height: 12.0),
                _buildSubtitle(),
                SizedBox(height: 32.0),
                _buildInfoCards(),
                SizedBox(height: 24.0),
                _buildFooter(),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon() {
    return Container(
      width: 100.0,
      height: 100.0,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF22D3EE), Color(0xFF06B6D4), Color(0xFF0891B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20.0,
            offset: Offset(0, 8.0),
          ),
        ],
      ),
      child: Icon(
        Icons.air,
        color: Colors.white,
        size: 48.0,  // 🔥 Icon lebih relevant
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      "AeroSafe",  // 🔥 NEW NAME!
      style: GoogleFonts.poppins(
        fontSize: 32.0,  // 🔥 Slightly bigger
        fontWeight: FontWeight.w900,  // 🔥 Bolder
        color: Colors.white,
        height: 1.1,
        shadows: [
          Shadow(
            color: Colors.black54,
            offset: Offset(0, 2.0),
            blurRadius: 4.0,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle() {
    return Column(
      children: [
        Text(
          "v2.2",
          style: GoogleFonts.poppins(
            fontSize: 16.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFF22D3EE),
            height: 1.0,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8.0),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 14.0, horizontal: 20.0),  // 🔥 Slightly taller
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.04)],
            ),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12.0,
                offset: Offset(0, 4.0),
              ),
            ],
          ),
          child: Text(
            "Hospital Air Quality\nBuilt with ❤️ for patient safety",  // 🔥 AeroSafe tagline
            style: GoogleFonts.poppins(
              fontSize: 15.0,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.95),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCards() {
    return Column(
      children: [
        _infoCard(
          icon: Icons.science,
          title: "Real-time",
          subtitle: "CO₂, PM2.5, Suhu & RH",
        ),
        SizedBox(height: 12.0),
        _infoCard(
          icon: Icons.security,
          title: "AQI Alert",
          subtitle: "Premium to Critical",
        ),
        SizedBox(height: 12.0),
        _infoCard(
          icon: Icons.shield,
          title: "Patient Safe",  // 🔥 AeroSafe themed
          subtitle: "Healthcare First",
        ),
      ],
    );
  }

  Widget _infoCard({required IconData icon, required String title, required String subtitle}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.07), Colors.white.withOpacity(0.03)],
        ),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10.0,
            offset: Offset(0, 4.0),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44.0,
            height: 44.0,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF22D3EE), Color(0xFF06B6D4)]),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22.0),
          ),
          SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2.0),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Color(0xFFF59E0B).withOpacity(0.2),
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: Color(0xFFF59E0B).withOpacity(0.4), width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite, color: Color(0xFFF59E0B), size: 16.0),
              SizedBox(width: 6.0),
              Text(
                "Made with ❤️",
                style: GoogleFonts.poppins(
                  color: Color(0xFFF59E0B),
                  fontSize: 13.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.0),
        Text(
          "© 2024 AeroSafe",  // 🔥 NEW BRANDING!
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.6),
            fontSize: 12.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
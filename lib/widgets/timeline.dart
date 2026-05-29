import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class Timeline extends StatelessWidget {
  const Timeline({super.key});

  String _getChargingDate() {
    final date = DateTime.now().add(const Duration(days: 3));
    return DateFormat('d. MMMM yyyy', 'de_DE').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 330,
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 14,
                margin: const EdgeInsets.only(left: 36),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.orange, Colors.orangeAccent, Colors.grey.shade400, Colors.grey.shade400],
                    stops: const [0.0, 0.5, 0.7, 1.0],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildItem(
              icon: Icons.lock_outline,
              color: Colors.orange,
              title: "Heute",
              description: "Schalte alle Funktionen der App frei, wie z. B. KI-Gesundheits-Hilfe und mehr.",
            ),
          ),
          Positioned(
            top: 110,
            left: 0,
            right: 0,
            child: _buildItem(
              icon: Icons.notifications_none,
              color: Colors.orange,
              title: "In 2 Tagen – Erinnerung",
              description: "Wir senden dir eine Erinnerung, dass deine Testphase bald endet.",
            ),
          ),
          Positioned(
            top: 220,
            left: 0,
            right: 0,
            child: _buildItem(
              icon: Icons.workspace_premium,
              color: Colors.black,
              title: "In 3 Tagen – Abrechnung beginnt",
              description: "Am ${_getChargingDate()} wird dir der Betrag berechnet, sofern du nicht vorher kündigst.",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Center(child: Icon(icon, color: Colors.white, size: 22)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade700,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

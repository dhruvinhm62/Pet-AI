import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class SourceLinks extends StatelessWidget {
  const SourceLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final sources = [
      "https://de.wikipedia.org/wiki/Haushund",
      "https://www.anicura.de/fuer-tierbesitzer/hund/wissensbank/trachtigkeit-und-geburt-bei-der-huendin/",
      "https://praxistipps.focus.de/tragzeit-von-hunden-das-muessen-sie-wissen_179851",
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Die folgenden Quellen wurden verwendet, um diese Gesundheitsinformationen zu erstellen:",
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
          ),
          // const SizedBox(height: 12),
          ...sources.map(
            (url) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: TextButton(
                style: ButtonStyle(padding: WidgetStateProperty.all(EdgeInsets.zero)),
                onPressed: () {
                  launchUrl(Uri.parse(url));
                },
                child: Text(
                  '• $url',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

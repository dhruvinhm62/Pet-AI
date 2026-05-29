import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dog_ai_app/widgets/primary_button.dart';

class ContactInformationBottomSheet extends StatelessWidget {
  const ContactInformationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and title
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.black87,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          'Kontaktinformationen',
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  Text(
                    'Verwalte deine Mobilnummern und E-Mail-Adressen, damit deine Kontaktinformationen korrekt und aktuell sind.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Contact item
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined, color: Colors.black),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'haikhabarhai@gmail.com',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.black45),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Button pinned to bottom
          Positioned(
            bottom: 80,
            left: 16,
            right: 16,
            child: PrimaryButton(
              label: 'Neuen Kontakt hinzufügen',
              onPressed: () {
                // Handle add contact logic
              },
              enabledColor: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}

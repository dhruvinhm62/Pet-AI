import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/custom_dropdown_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class BasicsSection extends StatelessWidget {
  final String? selectedBreed;
  final bool isOtherBreed;
  final String? selectedAge;
  final Function(String?) onBreedChanged;
  final Function(bool?) onOtherBreedChanged;
  final Function(String?) onAgeChanged;

  const BasicsSection({
    super.key,
    required this.selectedBreed,
    required this.isOtherBreed,
    required this.selectedAge,
    required this.onBreedChanged,
    required this.onOtherBreedChanged,
    required this.onAgeChanged,
  });

  static const List<String> _breedItems = [
    'Deutscher Schäferhund',
    'Bulldogge',
    'Golden Retriever',
    'Französische Bulldogge',
    'Labrador Retriever',
    'Pudel',
    'Beagle',
    'Rottweiler',
    'Yorkshire Terrier',
    'Boxer',
    'Dackel',
    'Deutsche Dogge',
    'Sibirischer Husky',
    'Dobermann',
    'Shih Tzu',
    'Chihuahua',
    'Australischer Schäferhund',
    'Cocker Spaniel',
    'Border Collie',
    'Akita',
    'Malteser',
    'Bichon Frisé',
    'Bernhardiner',
    'Berner Sennenhund',
    'Papillon',
    'Weimaraner',
    'Neufundländer',
    'Zwergspitz',
    'Englischer Setter',
    'Basenji',
    'Whippet',
    'Bullmastiff',
    'Alaskan Malamute',
    'Schottischer Terrier',
    'Airedale Terrier',
    'Cane Corso',
    'Irischer Setter',
    'Zwergschnauzer',
    'Havaneser',
    'Belgischer Malinois',
    'Shiba Inu',
    'Tibet Terrier',
    'Samojede',
    'Greyhound',
    'Pointer',
    'Lhasa Apso',
    'Japan Chin',
    'Saluki',
    'Afghanischer Windhund',
    'Irischer Wolfshund',
    'Kooikerhondje',
    'Leonberger',
    'Mastiff',
    'Mops',
    'Norwegischer Elchhund',
    'Pharaonenhund',
    'Rhodesian Ridgeback',
    'Russischer Schwarzer Terrier',
    'Schipperke',
    'Sealyham Terrier',
    'Spanischer Wasserhund',
    'Spinone Italiano',
    'Staffordshire Bullterrier',
    'Sussex Spaniel',
    'Tervueren',
    'Volpino Italiano',
    'West Highland White Terrier',
    'Wolfsspitz',
    'Xoloitzcuintli',
    'Schäferhund 333',
    'Ich kenne das Alter nicht',
  ];
  static const List<String> _ageItems = [
    '0–6 Monate',
    '7–12 Monate',
    '1–2 Jahre',
    '3–5 Jahre',
    '6–8 Jahre',
    '9–11 Jahre',
    '12 Jahre und älter',
    'Ich kenne das Alter nicht',
  ];

  OutlineInputBorder _circularBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> breedItems = List<String>.from(_breedItems);
    if (selectedBreed != null && !_breedItems.contains(selectedBreed)) {
      breedItems.add(selectedBreed!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SvgPicture.asset(AppAssets.basicsIcon),
            const SizedBox(width: 6),
            Text(
              'Allgemein',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Hunderasse',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
        ),
        const SizedBox(height: 4),
        Text(
          'Wählen Sie für Mischlinge 2',
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.borderGrey3),
        ),
        const SizedBox(height: 6),

        CustomDropdownMenu<String>(
          value: selectedBreed,
          items: breedItems,
          hint: 'Welche Rasse oder Mischung beschreibt deinen Hund am besten?',
          onChanged: onBreedChanged,
          itemAsString: (breed) => breed,
        ),

        const SizedBox(height: 14),
        Text(
          'Alter',
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
        ),
        const SizedBox(height: 4),
        Text(
          "Wählen Sie das Alter Ihres Hundes",
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.borderGrey3),
        ),
        const SizedBox(height: 6),

        CustomDropdownMenu<String>(
          value: selectedAge,
          items: _ageItems,
          hint: 'Wie alt ist dein Hund ungefähr?',
          onChanged: onAgeChanged,
          itemAsString: (age) => age,
        ),

        // const SizedBox(height: 12),
        // TextButton.icon(
        //   onPressed: onAdoptionDateToggle,
        //   style: TextButton.styleFrom(alignment: Alignment.centerLeft, padding: EdgeInsets.zero),
        //   icon: Container(
        //     width: 24,
        //     height: 24,
        //     decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
        //     child: const Icon(Icons.add, size: 16, color: Colors.white),
        //   ),
        //   label: Padding(
        //     padding: const EdgeInsets.only(left: 6),
        //     child: Text(
        //       'Fügen Sie ihr Adoptionsdatum hinzu',
        //       style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.blue),
        //     ),
        //   ),
        // ),
        // if (showAdoptionDate) ...[
        //   const SizedBox(height: 15),
        //   GestureDetector(
        //     onTap: () async {
        //       final now = DateTime.now();
        //       await showCupertinoModalPopup(
        //         context: context,
        //         builder: (_) => Container(
        //           height: 250,
        //           color: Colors.white,
        //           child: Column(
        //             children: [
        //               Row(
        //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //                 children: [
        //                   TextButton(
        //                     onPressed: () => Navigator.pop(context),
        //                     child: Text('Abbrechen', style: GoogleFonts.inter(fontSize: 16, color: Colors.black)),
        //                   ),
        //                   TextButton(
        //                     onPressed: () {
        //                       final date = DateTime(now.year, now.month, now.day);
        //                       onAdoptionDateChanged(date);
        //                       adoptionDateController.text =
        //                           '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
        //                       Navigator.pop(context);
        //                     },
        //                     child: Text('Fertig', style: GoogleFonts.inter(fontSize: 16, color: Colors.black)),
        //                   ),
        //                 ],
        //               ),
        //               Expanded(
        //                 child: CupertinoDatePicker(
        //                   mode: CupertinoDatePickerMode.date,
        //                   initialDateTime: now,
        //                   minimumYear: 2000,
        //                   maximumYear: 2030,
        //                   onDateTimeChanged: (date) {
        //                     onAdoptionDateChanged(date);
        //                     adoptionDateController.text =
        //                         '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
        //                   },
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       );
        //     },
        //     child: AbsorbPointer(
        //       child: TextFormField(
        //         controller: adoptionDateController,
        //         decoration: InputDecoration(
        //           hintText: 'mm/dd/yyyy',
        //           hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
        //           suffixIcon: const Icon(Icons.calendar_today, color: AppColors.borderGrey3),
        //           border: _circularBorder(AppColors.borderGrey3),
        //           enabledBorder: _circularBorder(AppColors.borderGrey3),
        //           focusedBorder: _circularBorder(AppColors.black, width: 2),
        //           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        //           filled: true,
        //           fillColor: AppColors.white,
        //         ),
        //         style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        //       ),
        //     ),
        //   ),
        // ],
      ],
    );
  }
}

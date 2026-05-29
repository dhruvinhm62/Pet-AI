import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/custom_dropdown_menu.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class HealthSection extends StatelessWidget {
  final bool showPregnancy;
  final TextEditingController weightController;
  final TextEditingController nutritionController;
  final TextEditingController exerciseController;
  final TextEditingController wormsController;
  final TextEditingController fleasController;
  final TextEditingController vaccinationController;
  final TextEditingController symptomsController;
  final TextEditingController pregnancyDateController;

  final String? selectedSex;
  final TextEditingController currentMedicationsController;
  final TextEditingController medicationAllergiesController;
  final TextEditingController healthConditionsController;

  final bool noCurrentMed;
  final bool noMedAllergies;
  final bool noHealthCond;

  final VoidCallback onPregnancyToggle;
  final Function(String) onWeightChanged;
  final Function(String?) onSexChanged;
  final Function(String) onCurrentMedicationsChanged;
  final Function(String) onMedicationAllergiesChanged;
  final Function(String) onHealthConditionsChanged;
  final Function(bool?) onNoCurrentMedChanged;
  final Function(bool?) onNoMedAllergiesChanged;
  final Function(bool?) onNoHealthCondChanged;
  final Function(DateTime?) onPregnancyDateChanged;

  const HealthSection({
    super.key,
    required this.showPregnancy,
    required this.weightController,
    required this.nutritionController,
    required this.exerciseController,
    required this.wormsController,
    required this.fleasController,
    required this.vaccinationController,
    required this.symptomsController,
    required this.pregnancyDateController,
    required this.selectedSex,
    required this.currentMedicationsController,
    required this.medicationAllergiesController,
    required this.healthConditionsController,
    required this.noCurrentMed,
    required this.noMedAllergies,
    required this.noHealthCond,
    required this.onPregnancyToggle,
    required this.onWeightChanged,
    required this.onSexChanged,
    required this.onCurrentMedicationsChanged,
    required this.onMedicationAllergiesChanged,
    required this.onHealthConditionsChanged,
    required this.onNoCurrentMedChanged,
    required this.onNoMedAllergiesChanged,
    required this.onNoHealthCondChanged,
    required this.onPregnancyDateChanged,
  });

  static const List<String> _sexItems = ['Männchen', 'Weibchen', 'Ich weiß nicht'];

  OutlineInputBorder _circularBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  void _showCupertinoDatePicker({
    required BuildContext context,
    required TextEditingController controller,
    required DateTime? initialDate,
    required Function(DateTime?) onDateSelected,
  }) async {
    final now = DateTime.now();
    await showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Colors.white,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Abbrechen', style: GoogleFonts.inter(fontSize: 16, color: Colors.black)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Fertig', style: GoogleFonts.inter(fontSize: 16, color: AppColors.black)),
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: initialDate ?? now,
                minimumYear: 2000,
                maximumDate: now,
                onDateTimeChanged: (date) {
                  controller.text =
                      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
                  onDateSelected(date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.favorite, color: AppColors.black),
            const SizedBox(width: 8),
            Text(
              'Gesundheit',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black),
            ),
          ],
        ),
        const SizedBox(height: 12),

        TextButton.icon(
          onPressed: onPregnancyToggle,
          style: TextButton.styleFrom(alignment: Alignment.centerLeft, padding: EdgeInsets.zero),
          icon: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
            child: const Icon(Icons.add, size: 16, color: Colors.white),
          ),
          label: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              'Trächtigkeit hinzufügen',
              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.blue),
            ),
          ),
        ),

        if (showPregnancy) ...[
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => _showCupertinoDatePicker(
              context: context,
              controller: pregnancyDateController,
              initialDate: null,
              onDateSelected: onPregnancyDateChanged,
            ),
            child: AbsorbPointer(
              child: TextFormField(
                controller: pregnancyDateController,
                decoration: InputDecoration(
                  hintText: 'Falls weiblich eine Trächtigkeit hinzufügen?',
                  hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
                  suffixIcon: const Icon(Icons.calendar_today, color: AppColors.borderGrey3),
                  border: _circularBorder(AppColors.borderGrey3),
                  enabledBorder: _circularBorder(AppColors.borderGrey3),
                  focusedBorder: _circularBorder(AppColors.black, width: 2),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  filled: true,
                  fillColor: AppColors.white,
                ),
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gewicht (kg)',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
            ),
            const SizedBox(height: 4),
            Text(
              "Es ist okay zu schätzen",
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.borderGrey3),
            ),
            const SizedBox(height: 6),
            Builder(
              builder: (context) {
                final currentWeight = weightController.text.trim();
                final weightItems = List<String>.from(weightOptions);
                if (currentWeight.isNotEmpty && !weightItems.contains(currentWeight)) {
                  weightItems.add(currentWeight);
                }
                return CustomDropdownMenu<String>(
                  value: currentWeight.isEmpty ? null : currentWeight,
                  items: weightItems,
                  hint: 'Wie viel wiegt dein Hund?',
                  onChanged: (weight) => onWeightChanged(weight ?? ''),
                  itemAsString: (weight) => weight,
                );
              },
            ),

            const SizedBox(height: 14),
          ],
        ),

        _buildLabel('Geschlecht'),
        CustomDropdownMenu<String>(
          value: selectedSex,
          items: _sexItems,
          hint: 'Welches Geschlecht hat dein Hund?',
          onChanged: onSexChanged,
          itemAsString: (item) => item,
        ),
        const SizedBox(height: 14),
        _buildTextField("Ernährung", nutritionController, "Was frisst dein Hund und wie oft am Tag?"),
        _buildTextField("Bewegungsgewohnheiten", exerciseController, "Wie viel Bewegung bekommt dein Hund täglich?"),
        _buildTextField("Würmer", wormsController, "Wann wurde dein Hund zuletzt entwurmt?"),
        _buildTextField("Flöhe & Zecken", fleasController, "Gibt es aktuell einen Schutz gegen Flöhe oder Zecken?"),
        _buildTextField("Impfung", vaccinationController, "Wann waren die letzten Impfungen?"),
        _buildTextField("Symptome", symptomsController, "Gibt es derzeit ungewöhnliche Symptome?"),

        _buildLabel('Medikamente'),
        AbsorbPointer(
          absorbing: noCurrentMed,
          child: Opacity(
            opacity: noCurrentMed ? 0.5 : 1.0,
            child: TextFormField(
              controller: currentMedicationsController,
              enabled: !noCurrentMed,
              cursorColor: AppColors.black,
              onChanged: onCurrentMedicationsChanged,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              maxLines: null,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: 'Nimmt dein Hund Medikamente?',
                hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
                border: _circularBorder(AppColors.borderGrey3),
                enabledBorder: _circularBorder(AppColors.borderGrey3),
                focusedBorder: _circularBorder(AppColors.black, width: 2),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                filled: true,
                fillColor: AppColors.white,
              ),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 14),

        _buildLabel('Allergien & Unverträglichkeiten'),
        AbsorbPointer(
          absorbing: noMedAllergies,
          child: Opacity(
            opacity: noMedAllergies ? 0.5 : 1.0,
            child: TextFormField(
              controller: medicationAllergiesController,
              enabled: !noMedAllergies,
              cursorColor: AppColors.black,
              onChanged: onMedicationAllergiesChanged,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              maxLines: null,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: 'Sind Allergien oder Unverträglichkeiten bekannt?',
                hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
                border: _circularBorder(AppColors.borderGrey3),
                enabledBorder: _circularBorder(AppColors.borderGrey3),
                focusedBorder: _circularBorder(AppColors.black, width: 2),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                filled: true,
                fillColor: AppColors.white,
              ),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // _buildLabel('Gesundheitszustand'),
        // AbsorbPointer(
        //   absorbing: noHealthCond,
        //   child: Opacity(
        //     opacity: noHealthCond ? 0.5 : 1.0,
        //     child: TextFormField(
        //       controller: healthConditionsController,
        //       enabled: !noHealthCond,
        //       cursorColor: AppColors.black,
        //       onChanged: onHealthConditionsChanged,
        //       onTapOutside: (_) => FocusScope.of(context).unfocus(),
        //       decoration: InputDecoration(
        //         hintText: 'Geben Sie Gesundheitszustand ein...',
        //         hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
        //         border: _circularBorder(AppColors.borderGrey3),
        //         enabledBorder: _circularBorder(AppColors.borderGrey3),
        //         focusedBorder: _circularBorder(AppColors.black, width: 2),
        //         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        //         filled: true,
        //         fillColor: AppColors.white,
        //       ),
        //       style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        //     ),
        //   ),
        // ),
        // _buildNoneCheckbox(noHealthCond, (c) {
        //   onNoHealthCondChanged(c ?? false);
        //   if (c == true) {
        //     healthConditionsController.clear();
        //     onHealthConditionsChanged('');
        //   }
        // }),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
    ),
  );

  Widget _buildTextField(String label, TextEditingController controller, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextFormField(
          controller: controller,
          cursorColor: AppColors.black,
          onTapOutside: (_) => FocusScope.of(Get.context!).unfocus(),
          maxLines: null,
          minLines: 1,
          textInputAction: TextInputAction.newline,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.borderGrey3),
            border: _circularBorder(AppColors.borderGrey3),
            enabledBorder: _circularBorder(AppColors.borderGrey3),
            focusedBorder: _circularBorder(AppColors.black, width: 2),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            filled: true,
            fillColor: AppColors.white,
          ),
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

List<String> weightOptions = [
  'Unter 5 kg',
  '5-10 kg',
  '11-20 kg',
  '21-30 kg',
  '31-40 kg',
  'Über 40 kg',
  'Ich kenne das Gewicht nicht',
];

import 'dart:developer';

import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

class AddCustomNotificationForm extends StatefulWidget {
  const AddCustomNotificationForm({super.key});
  static _AddCustomNotificationFormState? of(BuildContext context) =>
      context.findAncestorStateOfType<_AddCustomNotificationFormState>();

  @override
  State<AddCustomNotificationForm> createState() => _AddCustomNotificationFormState();
}

class _AddCustomNotificationFormState extends State<AddCustomNotificationForm> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();

  final _notifCtrl = Get.find<NotificationController>();
  final _homeCtrl = Get.find<HomeController>();

  PetModel? _selectedPet;
  bool _isSubmitting = false;

  final List<String> repeatOptions = ['Jährlich', 'Monatlich', 'Wöchentlich', 'Täglich'];
  String selectedRepeat = 'Jährlich';

  int selectedDay = 1;
  int selectedMonth = 1;
  int selectedYear = DateTime.now().year;
  int selectedHour = 9;

  List<int> get days => List.generate(31, (i) => i + 1);
  List<int> get months => List.generate(12, (i) => i + 1);
  List<int> get years => List.generate(10, (i) => DateTime.now().year + i);
  List<int> get hours => List.generate(24, (i) => i);

  @override
  void initState() {
    super.initState();
    // Always reset to defaults so a second (or subsequent) opening of the form
    // starts clean — not with values left over from the previous notification.
    selectedRepeat = 'Jährlich';
    selectedDay = 1;
    selectedMonth = 1;
    selectedYear = DateTime.now().year;
    selectedHour = 9;
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _showPetDialog() {
    showDialog(
      context: context,
      builder: (_) => Theme(
        data: Theme.of(context).copyWith(dialogBackgroundColor: Colors.white),
        child: AlertDialog(
          backgroundColor: Colors.white,
          title: Text('Haustier auswählen', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _homeCtrl.pets.length,
              itemBuilder: (ctx, i) {
                final pet = _homeCtrl.pets[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.black,
                    backgroundImage: pet.profilePhoto != null && pet.profilePhoto!.isNotEmpty
                        ? NetworkImage(pet.profilePhoto!)
                        : null,
                    child: pet.profilePhoto == null || pet.profilePhoto!.isEmpty
                        ? SvgPicture.asset(AppAssets.dogProfileSvg)
                        : null,
                  ),
                  title: Text(pet.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    pet.dogBreed ?? 'Unbekannte Rasse',
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
                  ),
                  onTap: () {
                    setState(() => _selectedPet = pet);
                    Navigator.pop(ctx);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Abbrechen', style: GoogleFonts.inter(color: Colors.grey[600])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollWheel({
    required List<dynamic> items,
    required int selectedIndex,
    required ValueChanged<int> onSelected,
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 100,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 32,
        diameterRatio: 1.5,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(initialItem: selectedIndex),
        onSelectedItemChanged: onSelected,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            final isSelected = index == selectedIndex;
            return Center(
              child: Text(
                items[index].toString().padLeft(2, '0'),
                style: GoogleFonts.inter(
                  fontSize: isSelected ? 16 : 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.black : Colors.grey,
                ),
              ),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildRepeatPicker(double width) {
    return SizedBox(
      width: width,
      height: 100,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 32,
        diameterRatio: 1.5,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(initialItem: repeatOptions.indexOf(selectedRepeat)),
        onSelectedItemChanged: (i) => setState(() => selectedRepeat = repeatOptions[i]),
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, i) {
            final isSelected = repeatOptions[i] == selectedRepeat;
            return Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) const Icon(Icons.repeat, size: 14, color: Colors.black),
                  if (isSelected) const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      repeatOptions[i],
                      style: GoogleFonts.inter(
                        fontSize: isSelected ? 12 : 11,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? Colors.black : Colors.grey,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
          childCount: repeatOptions.length,
        ),
      ),
    );
  }

  Widget _buildDateTimePickers(double dayWidth, double monthWidth, double yearWidth, double hourWidth) {
    final List<Widget> pickers = [];

    if (selectedRepeat == 'Jährlich') {
      pickers.addAll([
        _buildScrollWheel(
          items: days,
          selectedIndex: selectedDay - 1,
          onSelected: (i) => setState(() => selectedDay = days[i]),
          width: dayWidth,
        ),
        const Text('.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildScrollWheel(
          items: months,
          selectedIndex: selectedMonth - 1,
          onSelected: (i) => setState(() => selectedMonth = months[i]),
          width: monthWidth,
        ),
        const Text('.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        _buildScrollWheel(
          items: years,
          selectedIndex: selectedYear - DateTime.now().year,
          onSelected: (i) => setState(() => selectedYear = years[i]),
          width: yearWidth,
        ),
      ]);
    } else if (selectedRepeat == 'Monatlich') {
      pickers.addAll([
        _buildScrollWheel(
          items: days,
          selectedIndex: selectedDay - 1,
          onSelected: (i) => setState(() => selectedDay = days[i]),
          width: dayWidth,
        ),
        const SizedBox(width: 4),
        Text(
          'Tag',
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey[700]),
        ),
      ]);
    } else if (selectedRepeat == 'Wöchentlich') {
      // Weekly - show day of week picker
      final daysOfWeek = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];
      // Calculate day of week from selected date (1-7, Monday=1, Sunday=7)
      final date = DateTime(selectedYear, selectedMonth, selectedDay);
      final dayOfWeekIndex = (date.weekday - 1) % 7;
      
      pickers.addAll([
        _buildScrollWheel(
          items: daysOfWeek,
          selectedIndex: dayOfWeekIndex,
          onSelected: (i) {
            // Calculate the date for the selected day of week (next occurrence)
            final today = DateTime.now();
            final targetDayOfWeek = i + 1; // Convert 0-6 to 1-7 (Monday=1, Sunday=7)
            final currentDayOfWeek = today.weekday; // 1-7
            var daysToAdd = (targetDayOfWeek - currentDayOfWeek) % 7;
            if (daysToAdd == 0) daysToAdd = 7; // If same day, use next week
            final targetDate = today.add(Duration(days: daysToAdd));
            setState(() {
              selectedDay = targetDate.day;
              selectedMonth = targetDate.month;
              selectedYear = targetDate.year;
            });
          },
          width: 120,
        ),
      ]);
    }

    return Row(children: pickers);
  }


  Future<bool> _checkNotificationPermission() async {
    log('[AddNotificationWidget] Checking notification permission before saving');
    final status = await Permission.notification.status;
    log('[AddNotificationWidget] Current permission status: $status');
    log('[AddNotificationWidget] isGranted: ${status.isGranted}');
    log('[AddNotificationWidget] isDenied: ${status.isDenied}');
    log('[AddNotificationWidget] isPermanentlyDenied: ${status.isPermanentlyDenied}');

    if (!status.isGranted) {
      log('[AddNotificationWidget] Permission not granted, trying Firebase Messaging requestPermission first...');

      // Try Firebase Messaging requestPermission first - this may still show iOS system dialog
      // even if permission was previously denied
      bool firebasePermissionGranted = false;
      try {
        final notificationService = Get.find<NotificationService>();
        firebasePermissionGranted = await notificationService.requestPermissions();
        log('[AddNotificationWidget] Firebase Messaging requestPermission result: $firebasePermissionGranted');
      } catch (e) {
        log('[AddNotificationWidget] Error calling Firebase Messaging requestPermission: $e');
      }

      // If Firebase Messaging didn't grant permission, check status again
      if (!firebasePermissionGranted) {
        final newStatus = await Permission.notification.status;
        log('[AddNotificationWidget] Status after Firebase request: $newStatus');
        log('[AddNotificationWidget] New status isGranted: ${newStatus.isGranted}');

        if (!newStatus.isGranted) {
          log('[AddNotificationWidget] Permission still not granted, showing custom dialog');
          // Request failed or was rejected - show custom dialog to go to settings
          final goToSettings = await _showIOSPermissionDialog();
          log('[AddNotificationWidget] Custom dialog result: $goToSettings');
          if (goToSettings == true) {
            log('[AddNotificationWidget] User chose to go to settings');
            await openAppSettings();
          } else {
            log('[AddNotificationWidget] User cancelled going to settings');
          }
          // Don't proceed with saving if permission is not granted
          return false;
        } else {
          log('[AddNotificationWidget] Permission granted after Firebase request!');
        }
      } else {
        log('[AddNotificationWidget] Permission granted via Firebase Messaging!');
      }
    } else {
      log('[AddNotificationWidget] Permission already granted, proceeding');
    }

    return true;
  }

  Future<bool?> _showIOSPermissionDialog() async {
    return await showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text('Benachrichtigungen aktivieren'),
          content: const Text(
            'Um Benachrichtigungen zu erhalten, müssen Sie die Berechtigung in den Einstellungen aktivieren.',
          ),
          actions: [
            CupertinoDialogAction(
              isDefaultAction: false,
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Abbrechen', style: TextStyle(color: AppColors.iosBlue)),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Zu Einstellungen', style: TextStyle(color: AppColors.iosBlue)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPet == null) {
      Fluttertoast.showToast(msg: 'Bitte wählen Sie ein Haustier aus');
      return;
    }

    // Check notification permission before saving
    final hasPermission = await _checkNotificationPermission();
    if (!hasPermission) {
      // User didn't grant permission, don't proceed with saving
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final title = _selectedPet?.name ?? '';
      // Pass schedule data directly to avoid form state race condition
      await _notifCtrl.addCustomNotification(
        title,
        _descCtrl.text.trim(),
        _selectedPet!.petId,
        year: selectedYear,
        month: selectedMonth,
        day: selectedDay,
        hour: selectedHour,
        repeat: selectedRepeat,
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 360;
    final isExtraSmall = size.width < 340;

    final double repeatWidth = isExtraSmall
        ? 82
        : isSmall
        ? 88
        : 95;
    final double dayWidth = isExtraSmall
        ? 38
        : isSmall
        ? 42
        : 40;
    final double monthWidth = isExtraSmall
        ? 38
        : isSmall
        ? 42
        : 40;
    final double yearWidth = isExtraSmall
        ? 55
        : isSmall
        ? 60
        : 65;
    final double hourWidth = isExtraSmall
        ? 48
        : isSmall
        ? 52
        : 54;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: _showPetDialog,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_selectedPet != null)
                      CustomNetworkImage(
                        imageUrl: _selectedPet!.profilePhoto ?? AppAssets.dogProfile,
                        width: 34,
                        height: 34,
                        radius: 500,
                        isPetImage: true,
                      )
                    else
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 17,
                        child: SvgPicture.asset(AppAssets.dogProfileSvg, width: 22),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedPet?.name ?? 'Haustier auswählen',
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedPet == null
                                ? 'Tippen Sie hier, um ein Haustier auszuwählen'
                                : _selectedPet!.dogBreed ?? '',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 110,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildRepeatPicker(repeatWidth),
                    const SizedBox(width: 6),
                    _buildDateTimePickers(dayWidth, monthWidth, yearWidth, hourWidth),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        _buildScrollWheel(
                          items: hours,
                          selectedIndex: selectedHour,
                          onSelected: (i) => setState(() => selectedHour = hours[i]),
                          width: hourWidth,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Uhr',
                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              maxLines: 2,
              cursorColor: AppColors.black,
              decoration: InputDecoration(
                hintText: 'Beschreibung hinzufügen...',
                hintStyle: GoogleFonts.inter(color: AppColors.darkGrey.withOpacity(0.6), fontSize: 16),
                border: InputBorder.none,
              ),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.darkGrey),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Beschreibung erforderlich';
                // if (v.trim().length < 10) return 'Mind. 10 Zeichen';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _notifCtrl.showAddForm.value = false,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkGrey,
                      side: BorderSide(color: Colors.grey.shade400),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Abbrechen', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.black,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 16, height: 16, child: LoadingDialog())
                        : Text('Hinzufügen', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

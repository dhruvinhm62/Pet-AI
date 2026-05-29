import 'dart:developer';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/custom_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewNotificationScreen extends StatefulWidget {
  const NewNotificationScreen({super.key});

  @override
  State<NewNotificationScreen> createState() => _NewNotificationScreenState();
}

class _NewNotificationScreenState extends State<NewNotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController(text: 'Neue Erinnerung');
  final _descCtrl = TextEditingController();

  final _notifCtrl = Get.find<NotificationController>();
  final _homeCtrl = Get.find<HomeController>();

  PetModel? _selectedPet;
  DateTime _selectedDate = DateTime.now();

  // Set default initial time to current time + 1 hour, rounded to minute
  late DateTime _selectedTime;

  String _selectedRepeat = 'Nie';
  bool _isDatePickerExpanded = false;
  bool _isTimePickerExpanded = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Default selected time to current hour + 1
    final now = DateTime.now();
    _selectedTime = DateTime(now.year, now.month, now.day, now.hour + 1, 0);

    // Auto-select the first pet if available
    if (_homeCtrl.pets.isNotEmpty) {
      _selectedPet = _homeCtrl.pets.first;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    if (targetDate == today) {
      return 'Heute';
    } else if (targetDate == today.add(const Duration(days: 1))) {
      return 'Morgen';
    } else {
      return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _showPetSelectionDialog() {
    if (_homeCtrl.pets.isEmpty) {
      Fluttertoast.showToast(msg: 'Keine Haustiere gefunden');
      return;
    }

    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(
          'Haustier auswählen',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        actions: _homeCtrl.pets.map((pet) {
          return CupertinoActionSheetAction(
            onPressed: () {
              setState(() => _selectedPet = pet);
              Navigator.pop(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (pet.profilePhoto != null && pet.profilePhoto!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomNetworkImage(
                      imageUrl: pet.profilePhoto!,
                      width: 24,
                      height: 24,
                      radius: 12,
                      isPetImage: true,
                    ),
                  )
                else
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F7),
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(AppAssets.dogProfileSvg, width: 16),
                  ),
                const SizedBox(width: 10),
                Text(
                  pet.name,
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          isDestructiveAction: true,
          child: Text(
            'Abbrechen',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Future<bool> _checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) {
      bool firebasePermissionGranted = false;
      try {
        final notificationService = Get.find<NotificationService>();
        firebasePermissionGranted = await notificationService
            .requestPermissions();
      } catch (e) {
        log('[NewNotificationScreen] Error requesting permission: $e');
      }

      if (!firebasePermissionGranted) {
        final newStatus = await Permission.notification.status;
        if (!newStatus.isGranted) {
          if (!mounted) return false;
          final goToSettings = await showCupertinoDialog<bool>(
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
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(
                      'Abbrechen',
                      style: TextStyle(color: AppColors.iosBlue),
                    ),
                  ),
                  CupertinoDialogAction(
                    isDefaultAction: true,
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      'Zu Einstellungen',
                      style: TextStyle(color: AppColors.iosBlue),
                    ),
                  ),
                ],
              );
            },
          );
          if (goToSettings == true) {
            await openAppSettings();
          }
          return false;
        }
      }
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPet == null) {
      Fluttertoast.showToast(msg: 'Bitte wählen Sie ein Haustier aus');
      return;
    }

    final hasPermission = await _checkNotificationPermission();
    if (!hasPermission) return;

    setState(() => _isSubmitting = true);
    try {
      final title = _titleCtrl.text.trim();
      final body = _descCtrl.text.trim();
      final petId = _selectedPet!.petId;

      await _notifCtrl.addCustomNotification(
        title,
        body,
        petId,
        year: _selectedDate.year,
        month: _selectedDate.month,
        day: _selectedDate.day,
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
        repeat: _selectedRepeat,
      );

      // Dismiss screen
      Get.back();

      // Show review pop-up for the first-time custom notification save
      final prefs = await SharedPreferences.getInstance();
      final hasSavedFirst =
          prefs.getBool('first_custom_notification_saved') ?? false;
      if (!hasSavedFirst) {
        await prefs.setBool('first_custom_notification_saved', true);
        _showReviewPopup();
      }
    } catch (e) {
      log('[NewNotificationScreen] Error creating notification: $e');
      Fluttertoast.showToast(msg: 'Fehler beim Erstellen der Benachrichtigung');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _showReviewPopup() {
    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 10,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Gefällt Dir Pet AI?',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Custom artwork using assets/svgs/dogshield7.svg and a heart
                SvgPicture.asset(
                  AppAssets.dogShield,
                  height: 120,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 24),
                Text(
                  'Wir möchten unsere Nutzer nicht dazu drängen zu bezahlen sondern so viel kostenlose Dienste wie möglich anbieten. 🥲\n\nAber wir sind auf Nutzerzahlen also eure Unterstützung angewiesen! 🫶',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 0,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF3A3A3C),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      final InAppReview inAppReview = InAppReview.instance;
                      try {
                        if (await inAppReview.isAvailable()) {
                          await inAppReview.requestReview();
                        } else {
                          // Fallback to store page launch if in_app_review not available
                          await inAppReview.openStoreListing();
                        }
                      } catch (e) {
                        log('Error launching review flow: $e');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.iosBlue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      'Ja - 5 Sterne',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Nein danke',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 24),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Neue Benachrichtigung',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            height: 0,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CupertinoActivityIndicator(radius: 8),
                  )
                : Text(
                    'Speichern',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iosBlue,
                      height: 0,
                    ),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Card 1: Text fields (Titel und Notizen)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Titel',
                        hintStyle: GoogleFonts.inter(
                          color: const Color(0xFFC7C7CC),
                          fontSize: 16,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return 'Titel erforderlich';
                        return null;
                      },
                    ),
                    const Divider(
                      height: 1,
                      color: Color(0xFFE5E5EA),
                      indent: 16,
                    ),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 1,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Notizen',
                        hintStyle: GoogleFonts.inter(
                          color: const Color(0xFFC7C7CC),
                          fontSize: 16,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Card 2: Row settings (Datum & Uhrzeit)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    // Date row
                    _buildRow(
                      leading: SvgPicture.asset(AppAssets.calenderBadge),
                      title: 'Datum',
                      subtitle: _formatDate(_selectedDate),
                      subtitleColor: AppColors.iosBlue,
                      trailing: const SizedBox.shrink(),
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _isDatePickerExpanded = !_isDatePickerExpanded;
                          if (_isDatePickerExpanded) {
                            _isTimePickerExpanded = false;
                          }
                        });
                      },
                    ),

                    // Inline calendar expansion
                    if (_isDatePickerExpanded) ...[
                      const Divider(
                        height: 1,
                        color: Color(0xFFE5E5EA),
                        indent: 70,
                      ),
                      InlineCalendarPicker(
                        initialDate: _selectedDate,
                        onDateSelected: (date) {
                          setState(() {
                            _selectedDate = date;
                          });
                        },
                      ),
                    ],
                    Divider(
                      height: 1,
                      color: Color(0xFFE5E5EA),
                      indent: _isDatePickerExpanded ? 28 : 70,
                    ),

                    // Time row
                    _buildRow(
                      leading: SvgPicture.asset(AppAssets.badgeClock),
                      title: 'Uhrzeit',
                      subtitle: _formatTime(_selectedTime),
                      subtitleColor: AppColors.iosBlue,
                      trailing: const SizedBox.shrink(),
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _isTimePickerExpanded = !_isTimePickerExpanded;
                          if (_isTimePickerExpanded) {
                            _isDatePickerExpanded = false;
                          }
                        });
                      },
                    ),

                    // Inline time picker expansion
                    if (_isTimePickerExpanded) ...[
                      const Divider(
                        height: 1,
                        color: Color(0xFFE5E5EA),
                        indent: 70,
                      ),
                      SizedBox(
                        height: 180,
                        child: CupertinoTheme(
                          data: CupertinoThemeData(
                            textTheme: CupertinoTextThemeData(
                              dateTimePickerTextStyle: GoogleFonts.inter(
                                fontSize: 17,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          child: CupertinoDatePicker(
                            mode: CupertinoDatePickerMode.time,
                            initialDateTime: _selectedTime,
                            use24hFormat: true,
                            onDateTimeChanged: (DateTime newDateTime) {
                              setState(() {
                                _selectedTime = DateTime(
                                  _selectedDate.year,
                                  _selectedDate.month,
                                  _selectedDate.day,
                                  newDateTime.hour,
                                  newDateTime.minute,
                                );
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _buildRow(
                      leading: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F2FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          CupertinoIcons.repeat,
                          color: AppColors.iosBlue,
                          size: 21,
                        ),
                      ),
                      title: 'Wiederholen',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedRepeat,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              color: const Color(0xFF8E8E93),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 18,
                            color: Color(0xFFC3C3C5),
                          ),
                        ],
                      ),
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        Get.to(
                          () => RepeatSelectionScreen(
                            initialRepeat: _selectedRepeat,
                            onSaveRequested: (String repeatValue) async {
                              _selectedRepeat = repeatValue;
                              // Directly save notification from Repeat Screen
                              await _submit();
                            },
                            onSelectChanged: (String repeatValue) {
                              setState(() {
                                _selectedRepeat = repeatValue;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow({
    Widget? leading,
    required String title,
    String? subtitle,
    Color? subtitleColor,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: subtitleColor ?? Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class InlineCalendarPicker extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onDateSelected;

  const InlineCalendarPicker({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
  });

  @override
  State<InlineCalendarPicker> createState() => _InlineCalendarPickerState();
}

class _InlineCalendarPickerState extends State<InlineCalendarPicker> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  bool _showYearPicker = false;

  final List<String> _weekdays = ['MO', 'DI', 'MI', 'DO', 'FR', 'SA', 'SO'];
  final List<String> _months = [
    'Januar',
    'Februar',
    'März',
    'April',
    'Mai',
    'Juni',
    'Juli',
    'August',
    'September',
    'Oktober',
    'November',
    'Dezember',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _currentMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;
    final firstDayOffset =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showYearPicker = !_showYearPicker;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_months[_currentMonth.month - 1]} ${_currentMonth.year}',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _showYearPicker
                          ? CupertinoIcons.chevron_down
                          : CupertinoIcons.chevron_right,
                      size: 17,
                      color: AppColors.iosBlue,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (!_showYearPicker) ...[
                GestureDetector(
                  onTap: _prevMonth,
                  child: const Icon(
                    CupertinoIcons.chevron_left,
                    size: 22,
                    color: AppColors.iosBlue,
                  ),
                ),
                const SizedBox(width: 28),
                GestureDetector(
                  onTap: _nextMonth,
                  child: const Icon(
                    CupertinoIcons.chevron_right,
                    size: 22,
                    color: AppColors.iosBlue,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (_showYearPicker) ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.0,
              ),
              itemCount: 16,
              itemBuilder: (context, index) {
                final startYear = DateTime.now().year - 5;
                final year = startYear + index;
                final isSelected = year == _currentMonth.year;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentMonth = DateTime(year, _currentMonth.month, 1);
                      _showYearPicker = false;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.iosBlue
                          : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '$year',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _weekdays
                  .map(
                    (day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFC7C7CC),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: daysInMonth + firstDayOffset,
              itemBuilder: (context, index) {
                if (index < firstDayOffset) {
                  return const SizedBox.shrink();
                }
                final day = index - firstDayOffset + 1;
                final date = DateTime(
                  _currentMonth.year,
                  _currentMonth.month,
                  day,
                );
                final isSelected =
                    date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                    widget.onDateSelected(date);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.iosBlue
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$day',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class RepeatSelectionScreen extends StatefulWidget {
  final String initialRepeat;
  final Function(String) onSaveRequested;
  final Function(String) onSelectChanged;

  const RepeatSelectionScreen({
    super.key,
    required this.initialRepeat,
    required this.onSaveRequested,
    required this.onSelectChanged,
  });

  @override
  State<RepeatSelectionScreen> createState() => _RepeatSelectionScreenState();
}

class _RepeatSelectionScreenState extends State<RepeatSelectionScreen> {
  late String _selectedRepeat;
  final List<String> _options = [
    'Nie',
    'Täglich',
    'An Wochentagen',
    'An Wochenenden',
    'Wöchentlich',
    'Alle 2 Wochen',
    'Monatlich',
    'Alle 3 Monate',
    'Alle 6 Monate',
    'Jährlich',
  ];

  @override
  void initState() {
    super.initState();
    _selectedRepeat = widget.initialRepeat;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 24),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Neue Benachrichtigung',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black,
            height: 0,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              // Dismiss repeat screen
              Get.back();
              // Trigger save callback in the parent screen
              widget.onSaveRequested(_selectedRepeat);
            },
            child: Text(
              'Speichern',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.iosBlue,
                height: 0,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: List.generate(_options.length, (index) {
              final option = _options[index];
              final isSelected = option == _selectedRepeat;
              return Column(
                children: [
                  ListTile(
                    title: Text(
                      option,
                      style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            CupertinoIcons.checkmark,
                            color: AppColors.iosBlue,
                            size: 18,
                          )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedRepeat = option;
                      });
                      widget.onSelectChanged(option);
                    },
                  ),
                  if (index < _options.length - 1)
                    const Divider(
                      height: 1,
                      color: Color(0xFFE5E5EA),
                      indent: 16,
                    ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

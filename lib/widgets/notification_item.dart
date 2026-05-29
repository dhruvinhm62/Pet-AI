import 'dart:developer';

import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/models/notification_model.dart';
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
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationItem extends StatefulWidget {
  final NotificationModel notification;
  final VoidCallback onDelete;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onDelete,
  });

  @override
  State<NotificationItem> createState() => _NotificationItemState();
}

class _NotificationItemState extends State<NotificationItem> {
  final controller = Get.find<NotificationController>();
  final homeCtrl = Get.find<HomeController>();

  bool isExpanded = false;
  bool isSaving = false;

  late bool isEnabled;
  late String repeat;
  late int day;
  late int month;
  late int year;
  late int hour;

  final repeatOptions = ['Jährlich', 'Monatlich', 'Wöchentlich', 'Täglich'];

  TextEditingController? _titleCtrl;
  TextEditingController? _bodyCtrl;
  TextEditingController? _dateCtrl;
  TextEditingController? _timeCtrl;
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _bodyFocus = FocusNode();
  final FocusNode _dateFocus = FocusNode();
  final FocusNode _timeFocus = FocusNode();
  final GlobalKey<PopupMenuButtonState<String>> _dropdownKey =
      GlobalKey<PopupMenuButtonState<String>>();

  void _openDropdown() {
    _dropdownKey.currentState?.showButtonMenu();
  }

  @override
  void dispose() {
    _titleCtrl?.dispose();
    _bodyCtrl?.dispose();
    _dateCtrl?.dispose();
    _timeCtrl?.dispose();
    _titleFocus.dispose();
    _bodyFocus.dispose();
    _dateFocus.dispose();
    _timeFocus.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _syncStateFromNotification();
  }

  @override
  void didUpdateWidget(covariant NotificationItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notification != widget.notification) {
      _syncStateFromNotification();
    }
  }

  void _syncStateFromNotification() {
    final p = widget.notification.payload ?? {};
    isEnabled = p['is_enabled'] == true;

    // Check if notification has scheduled_for but no payload (from add form with old format)
    // In this case, we should show it as enabled if it has a schedule
    if (!isEnabled && widget.notification.scheduledFor != null) {
      isEnabled = true;
    }

    // Initialize all fields with default values to prevent LateInitializationError
    repeat = 'Täglich';
    day = 1;
    month = 1;
    year = DateTime.now().year;
    hour = 9;

    final freq = p['frequency']?.toString();

    // If no frequency in payload, check if we can infer from scheduled_for
    if (freq == null && widget.notification.scheduledFor != null) {
      // Notification was created with scheduled_for format, not frequency format
      // We'll default to daily and let user update it
      repeat = 'Täglich';
      hour = widget.notification.scheduledFor?.hour ?? 9;
      day = 1;
      month = 1;
      year = DateTime.now().year;
      return;
    }

    final actualFreq = freq ?? 'daily';
    final details = p['frequencyDetails'] ?? {};

    hour = _parseHour(details['time']);

    switch (actualFreq) {
      case 'annually':
      case 'yearly':
        repeat = 'Jährlich';
        final date = details['date']?.toString() ?? '01-01';
        final parts = date.split('-');
        // Handle both MM-DD and YYYY-MM-DD formats
        if (parts.length == 2) {
          // MM-DD format
          month = int.tryParse(parts[0]) ?? 1;
          day = int.tryParse(parts[1]) ?? 1;
          year = DateTime.now().year;
        } else if (parts.length >= 3) {
          // YYYY-MM-DD format
          year = int.tryParse(parts[0]) ?? DateTime.now().year;
          month = int.tryParse(parts[1]) ?? 1;
          day = int.tryParse(parts[2]) ?? 1;
        } else {
          // Fallback
          month = 1;
          day = 1;
          year = DateTime.now().year;
        }
        break;
      case 'weekly':
        repeat = 'Wöchentlich';
        // dayOfWeek comes as 0-6 (0=Monday, 6=Sunday) from API
        // Convert to 1-7 (1=Monday, 7=Sunday) for internal use
        final dayOfWeek = (details['dayOfWeek'] ?? 0) as int;
        day = dayOfWeek + 1; // Convert 0-6 to 1-7
        // Initialize month and year for weekly (not used but needed to avoid LateError)
        month = DateTime.now().month;
        year = DateTime.now().year;
        break;
      case 'monthly':
        repeat = 'Monatlich';
        day = int.tryParse(details['dayOfMonth']?.toString() ?? '1') ?? 1;
        month = DateTime.now().month;
        year = DateTime.now().year;
        break;
      case 'daily':
      default:
        repeat = 'Täglich';
        day = 1;
        month = 1;
        year = DateTime.now().year;
        break;
    }
  }

  /// Parses hour from API time string (Local Time) for display
  int _parseHour(dynamic time) {
    if (time is String && time.contains(':')) {
      return int.tryParse(time.split(':')[0]) ?? 9;
    }
    return 9;
  }

  PetModel? get pet => homeCtrl.pets.firstWhereOrNull(
    (p) => p.petId == widget.notification.petId,
  );

  bool get isAiSuggestion =>
      widget.notification.notificationType == NotificationType.aiNotification &&
      widget.notification.scheduledFor == null &&
      !widget.notification.isImportant;

  String _getTitleText() {
    final isAi =
        widget.notification.notificationType == NotificationType.aiNotification;
    if (isAi) {
      return pet?.name ?? 'Susi';
    } else {
      return widget.notification.title ?? pet?.name ?? '';
    }
  }

  Widget _buildLeadingIcon() {
    final isAi =
        widget.notification.notificationType == NotificationType.aiNotification;
    if (isAi) {
      return SvgPicture.asset(AppAssets.aiNotificationAnimation, height: 38);
    } else {
      if (pet != null) {
        // return CustomNetworkImage(
        //   imageUrl: pet!.profilePhoto ?? AppAssets.dogProfile,
        //   width: 34,
        //   height: 34,
        //   radius: 500,
        //   isPetImage: true,
        // );
        return SvgPicture.asset(AppAssets.dogSvg, height: 38);
      }
      return Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Color(0xFFE5E5EA),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.notifications, color: Colors.grey, size: 18),
      );
    }
  }

  String _getDateString() {
    if (isAiSuggestion) return '';
    final scheduledFor = widget.notification.scheduledFor?.toLocal();
    if (scheduledFor != null) {
      final isAi =
          widget.notification.notificationType ==
          NotificationType.aiNotification;
      final yearStr = isAi
          ? scheduledFor.year.toString().substring(
              scheduledFor.year.toString().length - 2,
            )
          : scheduledFor.year.toString();
      return '${scheduledFor.day.toString().padLeft(2, '0')}.${scheduledFor.month.toString().padLeft(2, '0')}.$yearStr';
    } else {
      final isAi =
          widget.notification.notificationType ==
          NotificationType.aiNotification;
      final yearStr = isAi
          ? year.toString().substring(year.toString().length - 2)
          : year.toString();
      return '${day.toString().padLeft(2, '0')}.${month.toString().padLeft(2, '0')}.$yearStr';
    }
  }

  String _getTimeString() {
    if (isAiSuggestion) return '';
    final scheduledFor = widget.notification.scheduledFor?.toLocal();
    if (scheduledFor != null) {
      return '${scheduledFor.hour.toString().padLeft(2, '0')}:${scheduledFor.minute.toString().padLeft(2, '0')}';
    } else {
      return '${hour.toString().padLeft(2, '0')}:00';
    }
  }

  String _getFreqString() {
    if (isAiSuggestion) return 'Täglich';
    if (widget.notification.notificationType ==
        NotificationType.aiNotification) {
      if (widget.notification.isImportant) {
        return repeat;
      }
    } else {
      final p = widget.notification.payload ?? {};
      final freq = p['frequency']?.toString();
      if (freq == null || freq.isEmpty || freq == 'Nie') {
        return 'Einmalig';
      } else {
        return repeat;
      }
    }
    return 'Einmalig';
  }

  List<InlineSpan> _buildDateTimeFrequencySpans() {
    if (isAiSuggestion) {
      return [
        TextSpan(
          text: 'Zeitplan aktualisieren',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.iosBlue,
            decoration: TextDecoration.underline,
          ),
        ),
      ];
    }

    final scheduledFor = widget.notification.scheduledFor?.toLocal();
    String dateStr = '';
    String timeStr = '';

    if (scheduledFor != null) {
      final isAi =
          widget.notification.notificationType ==
          NotificationType.aiNotification;
      final yearStr = isAi
          ? scheduledFor.year.toString().substring(
              scheduledFor.year.toString().length - 2,
            )
          : scheduledFor.year.toString();

      dateStr =
          '${scheduledFor.day.toString().padLeft(2, '0')}.${scheduledFor.month.toString().padLeft(2, '0')}.$yearStr';
      timeStr =
          '${scheduledFor.hour.toString().padLeft(2, '0')}:${scheduledFor.minute.toString().padLeft(2, '0')}';
    } else {
      final isAi =
          widget.notification.notificationType ==
          NotificationType.aiNotification;
      final yearStr = isAi
          ? year.toString().substring(year.toString().length - 2)
          : year.toString();

      dateStr =
          '${day.toString().padLeft(2, '0')}.${month.toString().padLeft(2, '0')}.$yearStr';
      timeStr = '${hour.toString().padLeft(2, '0')}:00';
    }

    String freqStr = '';
    if (widget.notification.notificationType ==
        NotificationType.aiNotification) {
      if (widget.notification.isImportant) {
        freqStr = repeat;
      }
    } else {
      final p = widget.notification.payload ?? {};
      final freq = p['frequency']?.toString();
      if (freq == null || freq.isEmpty || freq == 'Nie') {
        freqStr = 'Einmalig';
      } else {
        freqStr = repeat;
      }
    }

    final spans = <InlineSpan>[];

    if (dateStr.isEmpty) {
      spans.add(const TextSpan(text: 'Geplant'));
      return spans;
    }

    String mainText = dateStr;
    if (timeStr.isNotEmpty) {
      mainText += ', $timeStr';
    }
    spans.add(TextSpan(text: mainText));

    if (freqStr.isNotEmpty && freqStr != 'Nie') {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: SvgPicture.asset(AppAssets.frequency),
          ),
        ),
      );
      spans.add(TextSpan(text: freqStr));
    }

    return spans;
  }

  String getDisplayText() {
    if (!isEnabled &&
        widget.notification.scheduledFor == null &&
        !widget.notification.isImportant) {
      return 'Zeitplan aktualisieren';
    }

    if (!isEnabled &&
        widget.notification.scheduledFor == null &&
        widget.notification.isImportant) {
      return 'Wichtig (nicht wiederkehrend)';
    }

    if (widget.notification.scheduledFor != null &&
        (widget.notification.payload == null ||
            widget.notification.payload!.isEmpty)) {
      final scheduledDate = widget.notification.scheduledFor!;
      return 'Geplant für ${scheduledDate.day}.${scheduledDate.month.toString().padLeft(2, '0')}.${scheduledDate.year} um ${scheduledDate.hour.toString().padLeft(2, '0')}:00 Uhr';
    }

    switch (repeat) {
      case 'Täglich':
        return 'Täglich um ${hour.toString().padLeft(2, '0')}:00 Uhr';
      case 'Wöchentlich':
        final days = [
          'Montag',
          'Dienstag',
          'Mittwoch',
          'Donnerstag',
          'Freitag',
          'Samstag',
          'Sonntag',
        ];
        final dayIndex = (day - 1).clamp(0, 6);
        return 'Jeden ${days[dayIndex]} um ${hour.toString().padLeft(2, '0')}:00 Uhr';
      case 'Jährlich':
        return 'Jährlich am $day.${month.toString().padLeft(2, '0')}. um ${hour.toString().padLeft(2, '0')}:00 Uhr';
      case 'Monatlich':
        return 'Monatlich am $day. um ${hour.toString().padLeft(2, '0')}:00 Uhr';
      default:
        return 'Geplant';
    }
  }

  Future<bool> _checkNotificationPermission() async {
    log('[NotificationItem] Checking notification permission');
    final status = await Permission.notification.status;
    log('[NotificationItem] Current permission status: $status');
    log('[NotificationItem] isGranted: ${status.isGranted}');
    log('[NotificationItem] isDenied: ${status.isDenied}');
    log(
      '[NotificationItem] isPermanentlyDenied: ${status.isPermanentlyDenied}',
    );

    if (!status.isGranted) {
      log(
        '[NotificationItem] Permission not granted, trying Firebase Messaging requestPermission first...',
      );

      bool firebasePermissionGranted = false;
      try {
        final notificationService = Get.find<NotificationService>();
        firebasePermissionGranted = await notificationService
            .requestPermissions();
        log(
          '[NotificationItem] Firebase Messaging requestPermission result: $firebasePermissionGranted',
        );
      } catch (e) {
        log(
          '[NotificationItem] Error calling Firebase Messaging requestPermission: $e',
        );
      }

      if (!firebasePermissionGranted) {
        final newStatus = await Permission.notification.status;
        log('[NotificationItem] Status after Firebase request: $newStatus');
        log('[NotificationItem] New status isGranted: ${newStatus.isGranted}');

        if (!newStatus.isGranted) {
          log(
            '[NotificationItem] Permission still not granted, showing custom dialog',
          );
          final goToSettings = await _showIOSPermissionDialog();
          log('[NotificationItem] Custom dialog result: $goToSettings');
          if (goToSettings == true) {
            log('[NotificationItem] User chose to go to settings');
            await openAppSettings();
          } else {
            log('[NotificationItem] User cancelled going to settings');
          }
          return false;
        } else {
          log('[NotificationItem] Permission granted after Firebase request!');
        }
      } else {
        log('[NotificationItem] Permission granted via Firebase Messaging!');
      }
    } else {
      log('[NotificationItem] Permission already granted, proceeding');
    }

    return true;
  }

  int _convertLocalHourToUtc(int localHour, {int? year, int? month, int? day}) {
    final date = year != null && month != null && day != null
        ? DateTime(year, month, day, localHour)
        : DateTime.now().copyWith(
            hour: localHour,
            minute: 0,
            second: 0,
            millisecond: 0,
            microsecond: 0,
          );

    return date.toUtc().hour;
  }

  Future<void> _saveSchedule() async {
    if (isSaving) return;

    final hasPermission = await _checkNotificationPermission();
    if (!hasPermission) {
      return;
    }

    setState(() => isSaving = true);

    String frequency = repeat == 'Wöchentlich'
        ? 'weekly'
        : repeat == 'Jährlich'
        ? 'annually'
        : repeat == 'Monatlich'
        ? 'monthly'
        : 'daily';

    final utcHour = _convertLocalHourToUtc(
      hour,
      year: year,
      month: month,
      day: day,
    );

    final timeString = '${utcHour.toString().padLeft(2, '0')}:00';

    Map<String, dynamic> frequencyDetails = {'time': timeString};

    if (frequency == 'weekly') {
      frequencyDetails['dayOfWeek'] = day - 1;
    }

    if (frequency == 'annually') {
      frequencyDetails['date'] =
          '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    }

    if (frequency == 'monthly') {
      frequencyDetails['dayOfMonth'] = day;
    }

    final payload = {
      'frequency': frequency,
      'frequencyDetails': frequencyDetails,
      'is_enabled': true,
    };

    final success = await controller.updateNotificationSchedule(
      widget.notification.id!,
      payload,
    );

    if (success && mounted) {
      setState(() {
        isEnabled = true;
        isExpanded = false;
      });
      if (!widget.notification.isImportant) {
        await controller.toggleImportance(widget.notification.id!, true);
      }
    }
    setState(() => isSaving = false);
  }

  Future<void> _onSwitchChanged(bool value) async {
    if (isSaving || widget.notification.id == null) return;

    if (value) {
      log('[NotificationItem] User trying to turn on notification switch');
      final hasPermission = await _checkNotificationPermission();
      if (!hasPermission) {
        return;
      }
    }

    setState(() => isSaving = true);

    if (value && !widget.notification.isImportant) {
      await controller.toggleImportance(widget.notification.id!, true);
      setState(() => isEnabled = true);
    } else if (!value && widget.notification.isImportant) {
      await controller.toggleImportance(widget.notification.id!, false);
      setState(() => isEnabled = false);
    }

    setState(() => isSaving = false);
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
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(widget.notification.id!),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete, color: Colors.white, size: 24),
            SizedBox(height: 4),
            Text(
              'Löschen',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        decoration: const BoxDecoration(color: Colors.transparent),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: (widget.notification.isImportant || isAiSuggestion)
              ? 1.0
              : 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLeadingIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() {
                            final isEditing =
                                controller.editingNotificationId.value ==
                                widget.notification.id;

                            if (isEditing) {
                              if (_titleCtrl == null) {
                                _titleCtrl = TextEditingController(
                                  text: widget.notification.title ?? '',
                                );
                                _bodyCtrl = TextEditingController(
                                  text: widget.notification.body ?? '',
                                );
                                _dateCtrl = TextEditingController(
                                  text: _getDateString(),
                                );
                                _timeCtrl = TextEditingController(
                                  text: _getTimeString(),
                                );

                                _titleCtrl!.addListener(() {
                                  controller.editingTitle.value =
                                      _titleCtrl!.text;
                                });
                                _bodyCtrl!.addListener(() {
                                  controller.editingBody.value =
                                      _bodyCtrl!.text;
                                });
                                _dateCtrl!.addListener(() {
                                  controller.editingDate.value =
                                      _dateCtrl!.text;
                                });
                                _timeCtrl!.addListener(() {
                                  controller.editingTime.value =
                                      _timeCtrl!.text;
                                });

                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (controller.focusField.value == 'title') {
                                    _titleFocus.requestFocus();
                                  } else if (controller.focusField.value ==
                                      'time') {
                                    _timeFocus.requestFocus();
                                  } else if (controller.focusField.value ==
                                      'date') {
                                    _dateFocus.requestFocus();
                                  } else if (controller.focusField.value ==
                                      'frequency') {
                                    _openDropdown();
                                  } else {
                                    _bodyFocus.requestFocus();
                                  }
                                });
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    controller: _titleCtrl,
                                    focusNode: _titleFocus,
                                    maxLines: null,
                                    keyboardType: TextInputType.multiline,
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                    cursorColor: AppColors.iosBlue,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    decoration: const InputDecoration(
                                      hintText: 'Titel',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  TextFormField(
                                    controller: _bodyCtrl,
                                    focusNode: _bodyFocus,
                                    maxLines: null,
                                    keyboardType: TextInputType.multiline,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.grey6,
                                    ),
                                    cursorColor: AppColors.iosBlue,
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    decoration: const InputDecoration(
                                      hintText: 'Notiz hinzufügen',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 75,
                                        child: TextFormField(
                                          controller: _dateCtrl,
                                          focusNode: _dateFocus,
                                          maxLines: 1,
                                          keyboardType: TextInputType.datetime,
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.grey6,
                                          ),
                                          cursorColor: AppColors.iosBlue,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) {
                                            controller.saveCurrentEdit();
                                          },
                                          decoration: const InputDecoration(
                                            hintText: 'Datum',
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        ', ',
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.grey6,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 48,
                                        child: TextFormField(
                                          controller: _timeCtrl,
                                          focusNode: _timeFocus,
                                          maxLines: 1,
                                          keyboardType: TextInputType.datetime,
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.grey6,
                                          ),
                                          cursorColor: AppColors.iosBlue,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) {
                                            controller.saveCurrentEdit();
                                          },
                                          decoration: const InputDecoration(
                                            hintText: 'Uhrzeit',
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SvgPicture.asset(AppAssets.frequency),
                                      const SizedBox(width: 4),
                                      PopupMenuButton<String>(
                                        key: _dropdownKey,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        color: const Color(0xFFF2F2F7),
                                        elevation: 1,
                                        offset: const Offset(0, 30),
                                        onSelected: (String newValue) {
                                          controller.editingFrequency.value =
                                              newValue;
                                        },
                                        itemBuilder: (BuildContext context) {
                                          final options = [
                                            'Täglich',
                                            'An Wochentagen',
                                            'An Wochenenden',
                                            'Wöchentlich',
                                            'Alle 2 Wochen',
                                            'Monatlich',
                                            'Alle 3 Monate',
                                            'Alle 6 Monate',
                                            'Jährlich',
                                            'Einmalig',
                                          ];
                                          final items =
                                              <PopupMenuEntry<String>>[];
                                          for (
                                            int i = 0;
                                            i < options.length;
                                            i++
                                          ) {
                                            final value = options[i];
                                            final isSelected =
                                                controller
                                                    .editingFrequency
                                                    .value ==
                                                value;
                                            items.add(
                                              PopupMenuItem<String>(
                                                value: value,
                                                height: 44,
                                                padding: EdgeInsets.zero,
                                                child: Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      if (isSelected)
                                                        const Icon(
                                                          Icons.check,
                                                          size: 18,
                                                          color: Colors.black,
                                                        )
                                                      else
                                                        const SizedBox(
                                                          width: 18,
                                                        ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        value,
                                                        style:
                                                            GoogleFonts.inter(
                                                              fontSize: 17,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              color:
                                                                  Colors.black,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                            if (i < options.length - 1) {
                                              items.add(
                                                const PopupMenuDivider(
                                                  height: 0,
                                                ),
                                              );
                                            }
                                          }
                                          return items;
                                        },
                                        child: Text(
                                          [
                                                'Täglich',
                                                'An Wochentagen',
                                                'An Wochenenden',
                                                'Wöchentlich',
                                                'Alle 2 Wochen',
                                                'Monatlich',
                                                'Alle 3 Monate',
                                                'Alle 6 Monate',
                                                'Jährlich',
                                                'Einmalig',
                                              ].contains(
                                                controller
                                                    .editingFrequency
                                                    .value,
                                              )
                                              ? controller
                                                    .editingFrequency
                                                    .value
                                              : 'Einmalig',
                                          style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.grey6,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            } else {
                              if (_titleCtrl != null) {
                                final oldTitle = _titleCtrl;
                                final oldBody = _bodyCtrl;
                                final oldDate = _dateCtrl;
                                final oldTime = _timeCtrl;
                                _titleCtrl = null;
                                _bodyCtrl = null;
                                _dateCtrl = null;
                                _timeCtrl = null;
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  oldTitle?.dispose();
                                  oldBody?.dispose();
                                  oldDate?.dispose();
                                  oldTime?.dispose();
                                });
                              }

                              final bool hasBody =
                                  widget.notification.body != null &&
                                  widget.notification.body!.isNotEmpty;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      controller.startEditing(
                                        widget.notification,
                                        focus: 'title',
                                        initialDate: _getDateString(),
                                        initialTime: _getTimeString(),
                                        initialFrequency: _getFreqString(),
                                      );
                                    },
                                    child: Text(
                                      _getTitleText(),
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    onTap: () {
                                      controller.startEditing(
                                        widget.notification,
                                        focus: 'body',
                                        initialDate: _getDateString(),
                                        initialTime: _getTimeString(),
                                        initialFrequency: _getFreqString(),
                                      );
                                    },
                                    child: Text(
                                      hasBody
                                          ? widget.notification.body!
                                          : 'Notiz hinzufügen',
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: hasBody
                                            ? AppColors.grey6
                                            : AppColors.grey4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  if (isAiSuggestion)
                                    GestureDetector(
                                      onTap: () {
                                        controller.startEditing(
                                          widget.notification,
                                          focus: 'date',
                                          initialDate: _getDateString(),
                                          initialTime: _getTimeString(),
                                          initialFrequency: _getFreqString(),
                                        );
                                      },
                                      child: Text(
                                        'Zeitplan aktualisieren',
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.iosBlue,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    )
                                  else
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (_getDateString().isNotEmpty)
                                          GestureDetector(
                                            onTap: () {
                                              controller.startEditing(
                                                widget.notification,
                                                focus: 'date',
                                                initialDate: _getDateString(),
                                                initialTime: _getTimeString(),
                                                initialFrequency:
                                                    _getFreqString(),
                                              );
                                            },
                                            child: Text(
                                              _getDateString() +
                                                  (_getTimeString().isNotEmpty
                                                      ? ', '
                                                      : ''),
                                              style: GoogleFonts.inter(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.grey6,
                                              ),
                                            ),
                                          )
                                        else
                                          GestureDetector(
                                            onTap: () {
                                              controller.startEditing(
                                                widget.notification,
                                                focus: 'date',
                                                initialDate: _getDateString(),
                                                initialTime: _getTimeString(),
                                                initialFrequency:
                                                    _getFreqString(),
                                              );
                                            },
                                            child: Text(
                                              'Geplant',
                                              style: GoogleFonts.inter(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.grey6,
                                              ),
                                            ),
                                          ),
                                        if (_getTimeString().isNotEmpty)
                                          GestureDetector(
                                            onTap: () {
                                              controller.startEditing(
                                                widget.notification,
                                                focus: 'time',
                                                initialDate: _getDateString(),
                                                initialTime: _getTimeString(),
                                                initialFrequency:
                                                    _getFreqString(),
                                              );
                                            },
                                            child: Text(
                                              _getTimeString() + ' ',
                                              style: GoogleFonts.inter(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.grey6,
                                              ),
                                            ),
                                          ),
                                        if (_getFreqString().isNotEmpty &&
                                            _getFreqString() != 'Nie')
                                          GestureDetector(
                                            onTap: () {
                                              controller.startEditing(
                                                widget.notification,
                                                focus: 'frequency',
                                                initialDate: _getDateString(),
                                                initialTime: _getTimeString(),
                                                initialFrequency:
                                                    _getFreqString(),
                                              );
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SvgPicture.asset(
                                                  AppAssets.frequency,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  _getFreqString(),
                                                  style: GoogleFonts.inter(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.grey6,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              );
                            }
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isSaving)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: LoadingDialog(),
                    )
                  else
                    Transform.scale(
                      scale: 0.85,
                      child: CupertinoSwitch(
                        value: widget.notification.isImportant,
                        onChanged: _onSwitchChanged,
                        activeColor: AppColors.green,
                      ),
                    ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 110,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(children: _buildPickers()),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => isExpanded = false),
                        child: const Text(
                          'Abbrechen',
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.black,
                        ),
                        onPressed: isSaving ? null : _saveSchedule,
                        child: isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: LoadingDialog(),
                              )
                            : const Text(
                                'Speichern',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPickers() {
    final List<Widget> widgets = [_repeatPicker(), const SizedBox(width: 8)];

    if (repeat == 'Wöchentlich') {
      widgets.addAll([
        _wheel(
          List.generate(7, (i) => i + 1),
          day - 1,
          (i) => setState(() => day = i + 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'][day - 1],
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ]);
    }

    if (repeat == 'Monatlich') {
      widgets.addAll([
        _wheel(
          List.generate(31, (i) => i + 1),
          day - 1,
          (i) => setState(() => day = i + 1),
        ),
        const SizedBox(width: 4),
        Text(
          'Tag',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
      ]);
    }

    if (repeat == 'Jährlich') {
      widgets.addAll([
        _wheel(
          List.generate(31, (i) => i + 1),
          day - 1,
          (i) => setState(() => day = i + 1),
        ),
        const Text(
          '.',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        _wheel(
          List.generate(12, (i) => i + 1),
          month - 1,
          (i) => setState(() => month = i + 1),
        ),
        const Text(
          '.',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        _wheel(
          List.generate(10, (i) => DateTime.now().year + i),
          year - DateTime.now().year,
          (i) => setState(() => year = DateTime.now().year + i),
        ),
      ]);
    }

    widgets.addAll([
      const SizedBox(width: 8),
      _wheel(
        List.generate(24, (i) => i),
        hour,
        (i) => setState(() => hour = i),
      ),
      const SizedBox(width: 4),
      Text(
        'Uhr',
        style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[700]),
      ),
    ]);

    return widgets;
  }

  Widget _repeatPicker() {
    // Calculate width based on longest option text
    final maxWidth = repeatOptions
        .map((opt) => opt.length)
        .reduce((a, b) => a > b ? a : b);
    final calculatedWidth = (maxWidth * 9.0).clamp(85.0, 110.0);

    return SizedBox(
      width: calculatedWidth,
      height: 100,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 32,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(
          initialItem: repeatOptions.indexOf(repeat),
        ),
        onSelectedItemChanged: (i) => setState(() => repeat = repeatOptions[i]),
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (_, i) => Center(
            child: Text(
              repeatOptions[i],
              style: GoogleFonts.inter(
                fontSize: repeatOptions[i] == repeat ? 13 : 11,
                fontWeight: repeatOptions[i] == repeat
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: repeatOptions[i] == repeat ? Colors.black : Colors.grey,
              ),
            ),
          ),
          childCount: repeatOptions.length,
        ),
      ),
    );
  }

  Widget _wheel(List<int> items, int selected, Function(int) onChange) {
    // Calculate width based on the longest item in the list
    final maxItemLength = items
        .map((item) => item.toString().length)
        .reduce((a, b) => a > b ? a : b);
    // Dynamic width calculation: base width per character, with min/max constraints
    final calculatedWidth = (maxItemLength * 12.0).clamp(42.0, 65.0);

    return SizedBox(
      width: calculatedWidth,
      height: 100,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 32,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(
          initialItem: selected.clamp(0, items.length - 1),
        ),
        onSelectedItemChanged: onChange,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (_, i) => Center(
            child: Text(
              items[i].toString().padLeft(2, '0'),
              style: GoogleFonts.inter(
                fontSize: selected == i ? 16 : 14,
                fontWeight: selected == i ? FontWeight.w600 : FontWeight.w400,
                color: selected == i ? Colors.black : Colors.grey,
              ),
            ),
          ),
          childCount: items.length,
        ),
      ),
    );
  }
}

import 'dart:developer';

import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/models/notification_model.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class SchedulePickerBottomSheet extends StatefulWidget {
  final NotificationModel notification;
  const SchedulePickerBottomSheet({super.key, required this.notification});

  @override
  State<SchedulePickerBottomSheet> createState() => _SchedulePickerBottomSheetState();
}

class _SchedulePickerBottomSheetState extends State<SchedulePickerBottomSheet> {
  final repo = Get.find<NotificationRepository>();

  String frequency = 'daily';
  int hour = 9;
  int dayOfWeek = 1;
  int dayOfMonth = 1;

  final hours = List.generate(24, (i) => i);
  final daysOfWeek = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
  final daysOfMonth = List.generate(31, (i) => i + 1);

  @override
  void initState() {
    super.initState();
    _parseCurrentSchedule();
  }

  void _parseCurrentSchedule() {
    final title = widget.notification.title ?? '';
    if (title.contains('täglich')) {
      frequency = 'daily';
      final match = RegExp(r'(\d+):00').firstMatch(title);
      hour = match != null ? int.parse(match.group(1)!) : 9;
    }
  }

  Widget _buildWheel(List<dynamic> items, int selected, Function(int) onChange, double width) {
    return SizedBox(
      width: width,
      height: 120,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 40,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(initialItem: selected),
        onSelectedItemChanged: onChange,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (ctx, i) => Center(child: Text(items[i].toString(), style: GoogleFonts.inter(fontSize: 18))),
          childCount: items.length,
        ),
      ),
    );
  }

  Future<void> _saveSchedule() async {
    // Convert local hour to UTC hour
    final localDateTime = DateTime.now().copyWith(hour: hour, minute: 0, second: 0, millisecond: 0, microsecond: 0);
    final utcDateTime = localDateTime.toUtc();
    final utcHour = utcDateTime.hour;
    
    final data = {
      "frequency": frequency,
      "frequencyDetails": frequency == 'daily' ? {"time": "${utcHour.toString().padLeft(2, '0')}:00"} : null,
      "is_enabled": true
    };

    log('[SchedulePicker] Updating schedule for ${widget.notification.id} → $data');
    final result = await repo.updateSchedule(widget.notification.id!, data);
    result.fold(
      (f) => Get.snackbar('Fehler', f.message),
      (_) {
        Get.back();
        Get.find<NotificationController>().getNotifications();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Wiederholung bearbeiten', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildWheel(hours, hour, (i) => setState(() => hour = i), 80),
              const SizedBox(width: 10),
              Text('Uhr', style: GoogleFonts.inter(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _saveSchedule,
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }
}
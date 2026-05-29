import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/models/notification_model.dart';
import 'package:dog_ai_app/modules/notifications/views/new_notification_screen.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/add_notification_widget.dart';
import 'package:dog_ai_app/widgets/notification_item.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    // Mark all notifications as seen when user visits the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<NotificationController>();
      controller.markAllNotificationsAsSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NotificationController>();
    final homeCtrl = Get.find<HomeController>();

    return GestureDetector(
      onTap: () {
        if (controller.editingNotificationId.value != null) {
          controller.saveCurrentEdit();
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6).copyWith(top: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SafeArea(
                child: Obx(() {
                  final isEditing = controller.editingNotificationId.value != null;
                  if (isEditing) {
                    return SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              controller.editingNotificationId.value = null;
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                            child: Container(
                              color: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: const Icon(Icons.arrow_back_ios_new, color: AppColors.iosBlue, size: 22),
                            ),
                          ),
                          Text(
                            'Geplant',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              controller.saveCurrentEdit();
                              FocusManager.instance.primaryFocus?.unfocus();
                            },
                            child: Container(
                              color: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: Text(
                                'Fertig',
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.iosBlue,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Row(
                    children: [
                      SvgPicture.asset(AppAssets.doglogotext, height: 40),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Get.to(() => const NewNotificationScreen()),
                        child: Container(
                          color: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: AppColors.iosBlue.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: SvgPicture.asset(
                                  AppAssets.plus,
                                  width: 12,
                                  height: 12,
                                  colorFilter: const ColorFilter.mode(AppColors.iosBlue, BlendMode.srcIn),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Neue Erinnerung',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.iosBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),

          const SizedBox(height: 30),

          Expanded(
            child: Obx(() {
              final allNotifications = controller.notifications.toList();

              // Merge all notifications (suggestions and reminders) into a single flat list
              final reminders = allNotifications.toList();

              // Sort reminders:
              // - AI suggestions (unscheduled recommendations) first
              // - AI reminders enabled second
              // - AI reminders disabled third
              // - Custom reminders enabled fourth
              // - Custom reminders disabled fifth
              reminders.sort((a, b) {
                int rank(NotificationModel n) {
                  final isAi = n.notificationType == NotificationType.aiNotification;
                  final isSuggestion = isAi && n.scheduledFor == null && !n.isImportant;
                  if (isSuggestion) return 0;
                  if (isAi && n.isImportant) return 1;
                  if (isAi && !n.isImportant) return 2;
                  if (!isAi && n.isImportant) return 3;
                  return 4;
                }
                return rank(a).compareTo(rank(b));
              });

              return RefreshIndicator(
                triggerMode: RefreshIndicatorTriggerMode.onEdge,
                // Only trigger refresh when user pulls down (overscroll with drag)
                notificationPredicate: (ScrollNotification notification) {
                  // Only handle notifications for the primary scrollable
                  if (notification.depth != 0) return false;

                  // Only allow refresh to start if the scroll position is at the top
                  if (notification is ScrollStartNotification) {
                    return notification.metrics.pixels == 0;
                  }

                  // Only allow refresh triggers if there is an active manual drag
                  // This prevents momentum scrolling from triggering the refresh
                  if (notification is ScrollUpdateNotification) {
                    return notification.dragDetails != null;
                  }
                  if (notification is OverscrollNotification) {
                    return notification.dragDetails != null;
                  }

                  return true;
                },
                onRefresh: () => controller.getNotifications(isFromRefresh: true),
                color: Colors.transparent,
                backgroundColor: Colors.transparent,
                strokeWidth: 0.0,
                elevation: 0,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    // ── Top section: AI suggestions ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Erinnerungen',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.iosBlue,
                                ),
                              ),
                              Obx(() {
                                final unseenCount = controller.unseenAiRecommendationCount;
                                if (unseenCount > 0) {
                                  return Container(
                                    margin: const EdgeInsets.only(left: 9),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1.5  ,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        "$unseenCount",
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          height: 0
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                            ],
                          ),
                          // Add custom notification form
                          if (controller.showAddForm.value)
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: AddCustomNotificationForm(),
                            ),

                          // AI access restricted warning
                          Obx(() {
                            if (controller.isAiAccessRestricted.value && !controller.isAiAccessWarningDismissed.value) {
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 10,),
                                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12,),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: AppColors.grey5,
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 1.0),
                                      child: SvgPicture.asset(AppAssets.warning, height: 16,),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Deine gesamten kostenlosen AI-Token wurden aufgebraucht. Du kannst die App weiterhin kostenlos nutzen. Aber um unsere Kosten zu decken, wird für die weitere Nutzung von Artificial Intelligence ein kostenpflichtiges Abonnement erforderlich.',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          height: 0,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.grey7,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: GestureDetector(
                                        onTap: controller.dismissAiAccessWarning,
                                        child: SvgPicture.asset(
                                          AppAssets.cancel,
                                          height: 35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        ],
                      ),
                    ),

                    // ── Empty state ──
                    if (allNotifications.isEmpty &&
                        !controller.showAddForm.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          height: Get.height * 0.35,
                          child: Center(
                            child:
                                controller.isLoading.value ||
                                    controller
                                        .isGeneratingDailyNotifications
                                        .value
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(height: Get.height * 0.22),
                                      const CupertinoActivityIndicator(),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Generiere AI-Benachrichtigungsempfehlungen...',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.grey4,
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView(
                                    children: [
                                      SizedBox(height: Get.height * 0.25),
                                      Text(
                                        'Noch keine Benachrichtigung',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.grey4,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                    // ── Reminders Section (Flat unified list) ──
                    if (reminders.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Column(
                        children: List.generate(reminders.length, (index) {
                          final n = reminders[index];
                          return Column(
                            children: [
                              NotificationItem(
                                notification: n,
                                onDelete: () => controller.deleteNotification(n.id ?? ''),
                              ),
                              if (index < reminders.length - 1)
                                const Divider(height: 1, color: Color(0xFFE5E5EA), indent: 56),
                            ],
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Footer ──
                    if (allNotifications.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        alignment: Alignment.topLeft,
                        child: Text(
                          'AI Antworten können Fehler beinhalten.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.borderGrey4,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          'Diese KI wird von mit xAI betrieben. KI-Antworten können Fehler enthalten. Eine eigenständige Prüfung der Informationen wird empfohlen. Wir können keine Haftung für Schäden oder Nachteile, die aus der Nutzung der Antworten entstehen übernehmen. Mit der Nutzung dieser App stimmen Sie zu, dass alle Ihre gespeicherten Angaben in anonymisierter Form verarbeitet und hierfür an XAI übermittelt werden.',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: AppColors.borderGrey3,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _buildAiBadge(),
                      const SizedBox(height: 40),
                    ],
                  ],
                ),
              );
            }),

            /*child: Obx(() {
              final allNotifications = controller.notifications.toList();

              // Non-important AI notifications shown in the top suggestions section
              final aiSuggestions = allNotifications
                  .where(
                    (n) =>
                        n.notificationType == NotificationType.aiNotification &&
                        !n.isImportant,
                  )
                  .toList();

              // Important AI notifications go into the pet-grouped section
              final importantAiNotifications = allNotifications
                  .where(
                    (n) =>
                        n.notificationType == NotificationType.aiNotification &&
                        n.isImportant,
                  )
                  .toList();

              final nonAiNotifications = allNotifications
                  .where(
                    (n) =>
                        n.notificationType != NotificationType.aiNotification,
                  )
                  .toList();

              // Pet-grouped section: important AI + important non-AI + scheduled non-AI
              final petGroupedCandidates = [
                ...importantAiNotifications,
                ...nonAiNotifications.where(
                  (n) => n.isImportant || n.scheduledFor != null,
                ),
              ];

              final bottomNotifications = nonAiNotifications.where((n) {
                if (n.isImportant) return false;
                return n.scheduledFor == null;
              }).toList();

              final Map<String, List<NotificationModel>> petGrouped = {};
              for (var n in petGroupedCandidates) {
                final key = n.petId ?? 'unknown';
                petGrouped.putIfAbsent(key, () => []).add(n);
              }
              // Within each pet group: important AI first, then others
              for (final key in petGrouped.keys) {
                petGrouped[key]!.sort((a, b) {
                  final aIsAi =
                      a.notificationType == NotificationType.aiNotification;
                  final bIsAi =
                      b.notificationType == NotificationType.aiNotification;
                  if (aIsAi && !bIsAi) return -1;
                  if (!aIsAi && bIsAi) return 1;
                  return 0;
                });
              }

              return RefreshIndicator(
                onRefresh: controller.getNotifications,
                color: Colors.transparent,
                backgroundColor: Colors.transparent,
                strokeWidth: 0.0,
                elevation: 0,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Intelligenter Gesundheitsassistent',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'Ai-Gesundheitsassistent Vorschläge',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              Obx(() {
                                final unseenCount =
                                    controller.unseenAiRecommendationCount;
                                if (unseenCount > 0) {
                                  return Container(
                                    margin: const EdgeInsets.only(left: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '$unseenCount',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Master toggle — show AI reminders as background push notifications
                          Obx(
                            () => Container(
                              margin: const EdgeInsets.only(top: 2, bottom: 8),
                              padding: const EdgeInsets.only(top: 2,bottom: 2,right: 3,left: 8),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.borderGrey2, width: 1),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Neue KI-Erinnerungen als Benachrichtigung erhalten',
                                      style: GoogleFonts.inter(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Switch(
                                    value: controller
                                        .isAiReminderPushEnabled
                                        .value,
                                    onChanged: controller.toggleAiReminderPush,
                                    activeTrackColor: AppColors.green,
                                    inactiveTrackColor: AppColors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Divider(color: AppColors.grey),

                          Obx(() {
                            if (controller.isLoading.value) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: AiNotificationLoadingWidget(),
                              );
                            }
                            return const SizedBox.shrink();
                          }),

                          if (controller.showAddForm.value)
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: AddCustomNotificationForm(),
                            ),

                          Obx(() {
                            if (controller.isAiAccessRestricted.value) {
                              return Container(
                                margin: EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Deine gesamten kostenlosen AI-Token wurden aufgebraucht. Leider können wir diese App nicht ohne finanzielle Unterstützung für die KI-Funktionen betreiben. Bitte Premium abonnieren, um das Feature weiterhin verwenden zu können.',
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),

                          ...aiSuggestions.map(
                            (n) => Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: NotificationItem(
                                notification: n,
                                onDelete: () =>
                                    controller.deleteNotification(n.id ?? ''),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (allNotifications.isEmpty && !controller.showAddForm.value)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: SizedBox(
                          height: Get.height * 0.35,
                          child: Center(
                            child:
                                controller.isLoading.value || controller.isGeneratingDailyNotifications.value
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(height: Get.height * 0.24),
                                      const CupertinoActivityIndicator(),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Generiere AI-Benachrichtigungsempfehlungen...',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.grey4,
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView(
                                    children: [
                                      SizedBox(height: Get.height * 0.25),
                                      Text(
                                        'Noch keine Benachrichtigung',
                                        style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.grey4,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),

                    ...petGrouped.entries.expand((entry) {
                      final petId = entry.key;
                      final list = entry.value;

                      String petName = 'Unbekanntes Haustier';
                      if (petId != 'unknown') {
                        final pet = homeCtrl.pets.firstWhereOrNull(
                          (p) => p.petId == petId,
                        );
                        if (pet != null) petName = pet.name;
                      }

                      return [
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                petName,
                                style: GoogleFonts.inter(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Divider(color: AppColors.grey),
                              const SizedBox(height: 15),
                            ],
                          ),
                        ),
                        ...list.map(
                          (n) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: NotificationItem(
                              notification: n,
                              onDelete: () =>
                                  controller.deleteNotification(n.id ?? ''),
                            ),
                          ),
                        ),
                      ];
                    }),
                    if (petGrouped.isEmpty && aiSuggestions.isEmpty)
                      const SizedBox(height: 24),
                    ...bottomNotifications.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: NotificationItem(
                          notification: n,
                          onDelete: () =>
                              controller.deleteNotification(n.id ?? ''),
                        ),
                      ),
                    ),
                    if (allNotifications.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 9),
                        alignment: Alignment.topLeft,
                        child: Text(
                          'AI Antworten können Fehler beinhalten.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.borderGrey4,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          'Diese KI wird von mit xAI betrieben. KI-Antworten können Fehler enthalten. Eine eigenständige Prüfung der Informationen wird empfohlen. Wir können keine Haftung für Schäden oder Nachteile, die aus der Nutzung der Antworten entstehen übernehmen. Mit der Nutzung dieser App stimmen Sie zu, dass alle Ihre gespeicherten Angaben in anonymisierter Form verarbeitet und hierfür an XAI übermittelt werden.',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: AppColors.borderGrey3,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _buildAiBadge(),
                      const SizedBox(height: 40),
                    ],
                  ],
                ),
              );
            }),*/
          ),
        ],
      ),
    ),
    );
  }

  // Widget _buildFooterText() {
  //   return RichText(
  //     text: TextSpan(
  //       children: [
  //         TextSpan(
  //           text:
  //               'Pet Ai erstellt dir einen vollständigen Vorsorge- und Pflegeplan damit du Hinweise erhältst wann du welche ',
  //           style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
  //         ),
  //         TextSpan(
  //           text: 'Untersuchungen, Pflegemaßnahmen ',
  //           style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black),
  //         ),
  //         TextSpan(
  //           text: 'und ',
  //           style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
  //         ),
  //         TextSpan(
  //           text: 'Vorsorge Termine ',
  //           style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black),
  //         ),
  //         TextSpan(
  //           text: 'wahrnehmen solltest.',
  //           style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.black),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildAiBadge() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade400, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/svgs/ai-icon.svg', width: 12, height: 12),
            const SizedBox(width: 6),
            Text(
              'Erstellt mit AI',
              style: GoogleFonts.inter(fontSize: 9, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

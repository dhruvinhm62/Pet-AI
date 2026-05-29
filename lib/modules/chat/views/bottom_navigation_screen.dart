import 'package:dog_ai_app/modules/chat/views/ai_chat_screen.dart';
import 'package:dog_ai_app/modules/notifications/controllers/notification_controller.dart';
import 'package:dog_ai_app/modules/notifications/views/notification_screen.dart';
import 'package:dog_ai_app/modules/pet_profile/controllers/home_controller.dart';
import 'package:dog_ai_app/modules/pet_profile/views/home_screen.dart';
import 'package:dog_ai_app/modules/profile/views/profile_screen.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/utils/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dog_ai_app/modules/auth/controllers/version_controller.dart';

class BottomNavigationScreen extends StatefulWidget {
  const BottomNavigationScreen({super.key});

  @override
  State<BottomNavigationScreen> createState() => _BottomNavigationScreenState();
}

class _BottomNavigationScreenState extends State<BottomNavigationScreen> {
  int _selectedIndex = 0;

  List<Widget> get _pages => <Widget>[AiChatScreen(), NotificationScreen(), HomeScreen(), ProfileScreen()];

  @override
  void initState() {
    super.initState();

    initializeNotificationService();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshCurrentPageData();
    });
  }

  initializeNotificationService() async {
    final notificationService = NotificationService();
    Get.put(notificationService);
    await notificationService.initialize(requestPermission: false);
  }

  void _refreshCurrentPageData() {
    try {
      switch (_selectedIndex) {
        case 0:
          break;
        case 1:
          final notificationController = Get.find<NotificationController>();
          notificationController.getNotifications();
          break;
        case 2: // HomeScreen
          final homeController = Get.find<HomeController>();
          homeController.fetchPets(showLoading: false);
          break;
        case 3: // ProfileScreen
          break;
      }
    } catch (e) {
      debugPrint('Controller refresh error: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _refreshCurrentPageData();
  }

  Widget _buildNavItem({
    required String activeAsset,
    required String inactiveAsset,
    required int index,
    double width = 32,
    bool showBottomLine = false,
    int? badgeCount,
  }) {
    final bool isSelected = _selectedIndex == index;
    final String asset = isSelected ? activeAsset : inactiveAsset;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset(
                asset,
                width: width,
                height: width,
                colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
              ),
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  ),
                ),
            ],
          ),
        ),
        if (showBottomLine)
          Container(
            height: 3,
            width: 32,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.black : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(top: false, bottom: false, child: _pages[_selectedIndex]),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              final versionController = Get.find<VersionController>();
              if (!versionController.isUpdateAvailable.value) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () async {
                    final url = versionController.storeUrl;
                    if (await canLaunchUrl(Uri.parse(url))) {
                      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Aktualisieren PetAI',
                      style: TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            }),
            Container(
              decoration: BoxDecoration(color: AppColors.white),
              child: Theme(
                data: Theme.of(context).copyWith(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Obx(() {
                  final notificationController = Get.find<NotificationController>();
                  final unseenCount = notificationController.unseenAiRecommendationCount;
                  return BottomNavigationBar(
                    backgroundColor: AppColors.white,
                    type: BottomNavigationBarType.fixed,
                    currentIndex: _selectedIndex,
                    onTap: _onItemTapped,
                    selectedFontSize: 0,
                    unselectedFontSize: 0,
                    elevation: 0,
                    items: [
                      BottomNavigationBarItem(
                        icon: _buildNavItem(
                          activeAsset: AppIcons.homeactive,
                          inactiveAsset: AppIcons.homeinactive,
                          index: 0,
                        ),
                        label: '',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildNavItem(
                          activeAsset: AppIcons.notificationactive,
                          inactiveAsset: AppIcons.notificationinactive,
                          index: 1,
                          badgeCount: unseenCount,
                        ),
                        label: '',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildNavItem(activeAsset: AppIcons.petactive, inactiveAsset: AppIcons.petinactive, index: 2),
                        label: '',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildNavItem(
                          activeAsset: AppIcons.profileactive,
                          inactiveAsset: AppIcons.profileinactive,
                          index: 3,
                        ),
                        label: '',
                      ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

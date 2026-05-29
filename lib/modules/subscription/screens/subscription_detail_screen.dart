import 'package:dog_ai_app/modules/auth/views/onboarding_screen12.dart';
import 'package:dog_ai_app/modules/subscription/model/subscription_model.dart';
import 'package:dog_ai_app/store/store_manager.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionDetailScreen extends ConsumerWidget {
  final UserSubscriptionModel userSubscription;
  const SubscriptionDetailScreen({super.key, required this.userSubscription});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 30),
          child: GestureDetector(
            onTap: Get.back,
            child: const Icon(Icons.arrow_back_ios, color: AppColors.black),
          ),
        ),
        title: const Text(
          'Profil bearbeiten',
          style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSubscriptionCard(ref),
            const SizedBox(height: 24),
            _buildLegalLinks(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard(WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSubscriptionDetails(),
          if (_shouldShowButton()) ...[const SizedBox(height: 24), _buildActionButton()],
          const SizedBox(height: 16),
          _buildRestorePurchaseButton(ref),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(12),
            child: SvgPicture.asset(AppAssets.petLogo, width: 48, height: 48, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                userSubscription.subscriptionType.name == 'Kostenloser Nutzer'
                    ? 'Premium'
                    : userSubscription.subscriptionType.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              if (userSubscription.subscriptionPeriod != null) ...[
                const SizedBox(height: 4),
                Text(
                  userSubscription.subscriptionPeriod?.name ?? '',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubscriptionDetails() {
    if (userSubscription.subscriptionType == SubscriptionType.trial) {
      return _buildTrialDetails();
    } else if (userSubscription.subscriptionType == SubscriptionType.premium) {
      return _buildPremiumDetails();
    } else if (userSubscription.subscriptionType == SubscriptionType.cancelled) {
      return _buildCancelledDetails();
    }
    return const SizedBox.shrink();
  }

  Widget _buildTrialDetails() {
    return Column(
      children: [
        _buildDateRange(_formatDate(_getTrialStartDate()), _formatDate(_getTrialEndDate()), 'Testzeitraum'),
        const SizedBox(height: 16),
        _buildDaysRemaining(userSubscription.daysRemaining),
      ],
    );
  }

  DateTime? _getTrialStartDate() {
    return userSubscription.trialStartDate ?? userSubscription.createdAt;
  }

  DateTime? _getTrialEndDate() {
    if (userSubscription.trialEndDate != null) {
      return userSubscription.trialEndDate;
    }
    // If trial end date is null, calculate it from createdAt + 3 days
    if (userSubscription.createdAt != null) {
      return userSubscription.createdAt!.add(const Duration(days: 3));
    }
    return null;
  }

  Widget _buildPremiumDetails() {
    return Column(
      children: [
        _buildDateRange(
          _formatDate(userSubscription.subscriptionStartDate),
          _formatDate(userSubscription.subscriptionEndDate),
          'Aktives Abonnement',
        ),
        const SizedBox(height: 16),
        _buildDaysRemaining(userSubscription.daysRemaining),
      ],
    );
  }

  Widget _buildCancelledDetails() {
    return Column(
      children: [
        _buildDateRange(
          _formatDate(userSubscription.subscriptionStartDate),
          _formatDate(userSubscription.subscriptionEndDate),
          'Gekündigtes Abonnement',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cancel_outlined, size: 16, color: Colors.red[600]),
              const SizedBox(width: 8),
              Text(
                'Gekündigt am ${_formatDate(userSubscription.subscriptionEndDate)}',
                style: TextStyle(fontSize: 14, color: Colors.red[700], fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateRange(String startDate, String endDate, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500, letterSpacing: 0.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildDateChip(startDate, 'Start')),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 16, color: Colors.grey[400]),
              const SizedBox(width: 8),
              Expanded(child: _buildDateChip(endDate, 'Ende')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateChip(String date, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            date,
            style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysRemaining(int days) {
    Color color;
    String text;

    if (days > 7) {
      color = Colors.green;
      text = '$days Tage verbleibend';
    } else if (days > 0) {
      color = Colors.orange;
      text = 'Nur noch $days Tage';
    } else {
      color = Colors.red;
      text = 'Abgelaufen';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  bool _shouldShowButton() {
    return userSubscription.subscriptionType == SubscriptionType.trial ||
        userSubscription.subscriptionType == SubscriptionType.cancelled;
  }

  Widget _buildActionButton() {
    String buttonText;
    VoidCallback onPressed;
    Color buttonColor;

    if (userSubscription.subscriptionType == SubscriptionType.trial) {
      buttonText = 'Abonnement kaufen';
      buttonColor = Colors.blue[600]!;
      onPressed = () {
        Get.to(() => OnboardingScreen12(isFromSettings: true));
      };
    } else {
      buttonText = 'Erneut abonnieren';
      buttonColor = Colors.green[600]!;
      onPressed = () {
        Get.to(() => OnboardingScreen12(isFromSettings: true));
      };
    }

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [buttonColor, buttonColor.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: buttonColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              buttonText,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestorePurchaseButton(WidgetRef ref) {
    final storeState = ref.watch(storeManagerProvider);
    final isLoading = storeState.value?.isLoading == true;

    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading
              ? null
              : () async {
                  if (userSubscription.subscriptionType == SubscriptionType.free) {
                    Get.to(() => OnboardingScreen12(isFromSettings: true));
                    return;
                  }

                  final store = ref.read(storeManagerProvider.notifier);
                  try {
                    await store.restoreSubscription();
                    await Future.delayed(const Duration(milliseconds: 300));
                    final updatedState = ref.read(storeManagerProvider);
                    if (updatedState.hasValue && updatedState.value?.isActive == true) {
                      ErrorBanner.show(message: 'Käufe erfolgreich wiederhergestellt!');
                      Future.delayed(const Duration(milliseconds: 500), () {
                        Get.back();
                      });
                    } else {
                      ErrorBanner.show(message: 'Keine aktiven Käufe gefunden.');
                    }
                  } catch (e) {
                    ErrorBanner.show(message: 'Fehler beim Wiederherstellen der Käufe');
                  }
                },
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: isLoading
                ? SizedBox(width: 20, height: 20, child: CupertinoActivityIndicator())
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (userSubscription.subscriptionType != SubscriptionType.free)
                        Icon(Icons.restore, size: 20, color: Colors.grey[700]),
                      const SizedBox(width: 8),
                      Text(
                        userSubscription.subscriptionType == SubscriptionType.free
                            ? 'Premium kaufen'
                            : 'Käufe wiederherstellen',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegalLinks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.grey[600]),
          children: [
            const TextSpan(text: 'Mit der Nutzung stimmst du unseren '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () async {
                  const termsOfUseUrl = 'https://www.pet-ai.app/de-tc/';
                  final uri = Uri.parse(termsOfUseUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Nutzungsbedingungen konnten nicht geöffnet werden',
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  }
                },
                child: Text(
                  'Nutzungsbedingungen',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blue,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.blue,
                  ),
                ),
              ),
            ),
            const TextSpan(text: ', '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () async {
                  const privacyPolicyUrl = 'https://www.pet-ai.app/de-pp';
                  final uri = Uri.parse(privacyPolicyUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Datenschutzrichtlinie konnte nicht geöffnet werden',
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  }
                },
                child: Text(
                  'Datenschutzrichtlinien',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blue,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.blue,
                  ),
                ),
              ),
            ),
            const TextSpan(text: ' und Cookie-Richtlinien zu.'),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';

    final months = ['Jan.', 'Feb.', 'Mär.', 'Apr.', 'Mai', 'Jun.', 'Jul.', 'Aug.', 'Sep.', 'Okt.', 'Nov.', 'Dez.'];

    return '${date.day}. ${months[date.month - 1]} ${date.year}';
  }
}

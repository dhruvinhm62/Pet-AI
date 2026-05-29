import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/views/login_screen.dart';
import 'package:dog_ai_app/modules/auth/views/onboarding_screen12.dart';
import 'package:dog_ai_app/modules/auth/views/signup_screen.dart';
import 'package:dog_ai_app/modules/subscription/model/subscription_model.dart';
import 'package:dog_ai_app/modules/subscription/repository/subscription_repo.dart';
import 'package:dog_ai_app/modules/subscription/screens/subscription_detail_screen.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/widgets/error_banner.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController {
  final subscriptionRepo = Get.find<SubscriptionRepository>();
  final authRepo = Get.find<AuthRepository>();
  UserSubscriptionModel? userSubscription;

  void getUserSubscriptionStatus() async {
    final token = await SecureStorage().readToken();
    final userId = await SecureStorage().readUserId();

    if (token == userId) {
      ErrorBanner.show(message: 'Bitte registrieren Sie sich, um Ihre Profildetails anzuzeigen');
      Get.to(() => SignupScreen(isGuest: true));
      return;
    }

    LoadingDialog.show();
    final result = await subscriptionRepo.getSubscriptionStatus();
    Get.back();

    result.fold(
      (failure) {
        if (failure.message.contains('No subscription found for user')) {
          Get.to(() => OnboardingScreen12(isFromSettings: true));
          return;
        }
        ErrorBanner.show(message: failure.message);
      },
      (data) {
        userSubscription = data;
        update();
        Get.to(() => SubscriptionDetailScreen(userSubscription: data));
      },
    );
  }

  void deleteUser() async {
    LoadingDialog.show();
    final result = await authRepo.deleteUser();
    Get.back();

    result.fold(
      (failure) => ErrorBanner.show(message: failure.message),
      (_) => Get.offAll(() => LoginScreen()),
    );
  }
}
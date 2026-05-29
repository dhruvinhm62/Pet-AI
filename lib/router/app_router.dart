// import 'package:dog_ai_app/modules/auth/views/forgot_password_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/loading_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/login_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen1.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen10.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen11.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen12.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen2.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen3.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen5.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen6.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen7.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen9.dart';
// import 'package:dog_ai_app/modules/auth/views/onboarding_screen_8.dart';
// import 'package:dog_ai_app/modules/auth/views/onboardingscreen4.dart';
// import 'package:dog_ai_app/modules/auth/views/progress_complete_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/reset_password_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/signup_screen.dart';
// import 'package:dog_ai_app/modules/auth/views/splash_screen.dart';
// import 'package:dog_ai_app/modules/chat/views/bottom_navigation_screen.dart';
// import 'package:dog_ai_app/modules/chat/views/old_chats_screen.dart';
// import 'package:dog_ai_app/modules/pet_profile/models/pet_model.dart';
// import 'package:dog_ai_app/modules/pet_profile/views/add_new_pet_screen.dart';
// import 'package:dog_ai_app/modules/pet_profile/views/edit_pet_profile_screen.dart';
// import 'package:dog_ai_app/modules/pet_profile/views/home_screen.dart';
// import 'package:dog_ai_app/modules/pet_profile/views/pet_info_screen.dart';
// import 'package:dog_ai_app/modules/pet_profile/views/pet_profile_screen.dart';
// import 'package:dog_ai_app/utils/app_routes.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// final GoRouter appRouter = GoRouter(
//   initialLocation: AppRoutes.splash,
//   routes: [
//     GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
//     GoRoute(path: AppRoutes.onboarding1, builder: (context, state) => const OnboardingScreen1()),
//     GoRoute(path: AppRoutes.onboarding2, builder: (context, state) => const OnboardingScreen2()),
//     GoRoute(path: AppRoutes.onboarding3, builder: (context, state) => const OnboardingScreen3()),
//     GoRoute(path: AppRoutes.onboarding4, builder: (context, state) => const OnboardingScreen4()),
//     GoRoute(path: AppRoutes.onboarding5, builder: (context, state) => const OnboardingScreen5()),
//     GoRoute(path: AppRoutes.onboarding6, builder: (context, state) => const OnboardingScreen6()),
//     GoRoute(path: AppRoutes.onboarding7, builder: (context, state) => const OnboardingScreen7()),
//     GoRoute(path: AppRoutes.onboarding8, builder: (context, state) => const OnboardingScreen8()),
//     GoRoute(path: AppRoutes.onboarding9, builder: (context, state) => const OnboardingScreen9()),
//     GoRoute(path: AppRoutes.onboarding10, builder: (context, state) => const OnboardingScreen10()),
//     GoRoute(path: AppRoutes.onboarding11, builder: (context, state) => const OnboardingScreen11()),
//     GoRoute(path: AppRoutes.onboarding12, builder: (context, state) => const OnboardingScreen12()),
//     GoRoute(path: AppRoutes.loading, builder: (context, state) => const LoadingScreen()),
//     GoRoute(path: AppRoutes.pregnancyComplete, builder: (context, state) => const PregnancyCompleteScreen()),
//     GoRoute(
//       path: AppRoutes.petProfile,
//       builder: (context, state) {
//         final Pet? pet = state.extra as Pet?;
//         if (pet == null) {
//           return HomeScreen();
//         }
//         return PetProfileScreen(pet: pet);
//       },
//     ),

//     GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
//     GoRoute(path: AppRoutes.dashboard, builder: (context, state) => const BottomNavigationScreen()),
//     GoRoute(path: AppRoutes.signup, builder: (context, state) => const SignupScreen()),
//     GoRoute(path: AppRoutes.petInfo, builder: (context, state) => const PetInfoScreen()),
//     GoRoute(
//       path: AppRoutes.editProfile,
//       builder: (context, state) {
//         final pet = state.extra;
//         if (pet is Pet) {
//           return PetEditProfileScreen(pet: pet);
//         } else {
//           return const Scaffold(body: Center(child: Text('Invalid pet data')));
//         }
//       },
//     ),

//     GoRoute(path: AppRoutes.forgetpassword, builder: (context, state) => const ForgotPasswordScreen()),
//     GoRoute(path: AppRoutes.resetpassword, builder: (context, state) => const ResetPasswordScreen()),
//     GoRoute(path: AppRoutes.oldchats, builder: (context, state) => const OldChatsScreen()),
//     GoRoute(path: AppRoutes.newpet, builder: (context, state) => AddNewPetScreen()),
//   ],
// );

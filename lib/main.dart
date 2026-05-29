import 'package:dog_ai_app/l10n/app_localizations.dart';
import 'package:dog_ai_app/modules/auth/models/onboarding_model.dart';
import 'package:dog_ai_app/modules/auth/repository/auth_repo.dart';
import 'package:dog_ai_app/modules/auth/controllers/version_controller.dart';
import 'package:dog_ai_app/modules/auth/views/splash_screen.dart';
import 'package:dog_ai_app/modules/notifications/repository/notifcation_repository.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/modules/subscription/repository/subscription_repo.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/services/notification_service.dart';
import 'package:dog_ai_app/services/storage_service.dart';
import 'package:dog_ai_app/store/provider_observer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('de_DE');
  await GetStorage.init();

  Get.put<StorageService>(StorageService());
  Get.put<SecureStorage>(SecureStorage());
  Get.put<OnboardingData>(OnboardingData());
  Get.put<ApiService>(ApiService());
  Get.put(NotificationService());
  Get.put<AuthRepository>(AuthRepository(Get.find<ApiService>()));
  Get.put<PetRepository>(PetRepository());
  Get.put<SubscriptionRepository>(SubscriptionRepositoryImpl());
  Get.put<NotificationRepository>(NotificationRepositoryImpl());
  Get.put(VersionController());

  runApp(ProviderScope(observers: [Logger()], child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pet Ai',
      theme: ThemeData(primarySwatch: Colors.blue),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('de')],
      locale: const Locale('de'),
      home: const SplashScreen(),
    );
  }
}
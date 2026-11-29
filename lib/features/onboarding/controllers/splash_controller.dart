import 'dart:async';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:koin/data/services/settings_service.dart';
import 'package:koin/features/onboarding/screens/onboarding/onboarding.dart';
import 'package:koin/features/onboarding/screens/permissions/notification_permission.dart';
import 'package:koin/features/onboarding/screens/permissions/sms_permission.dart';
import 'package:koin/features/onboarding/screens/personal_info/personal_info.dart';
import 'package:koin/features/onboarding/screens/sms_data/sms_data.dart';
import 'package:koin/ingestion/ingestion_service.dart';
import 'package:koin/ingestion/sms_ingestor.dart';
import 'package:koin/navigation_menu.dart';
import 'package:koin/utils/logging/logger.dart';

class SplashController extends GetxController {
  static SplashController get instance => Get.find();

  @override
  void onReady() {
    super.onReady();
    _initialize();
  }

  Future<void> _initialize() async {
    FlutterNativeSplash.remove();

    await _checkAndNavigate();
  }

  Future<void> _checkAndNavigate() async {
    try {
      final settings = SettingsService.instance.value;

      // After the first import: pick up SMS that arrived while the app was closed, then listen live.
      if (settings.smsImportCompleted) {
        final ingestion = IngestionService.instance;
        ingestion.startLive();
        unawaited(
          ingestion.catchUp().catchError((Object e, StackTrace st) {
            AppLogger.error('SMS catch-up failed', e, st);
            return const IngestReport();
          }),
        );
      }

      // Navigate based on completion status
      if (!settings.onboardingCompleted) {
        unawaited(Get.offAll(() => const OnboardingScreen()));
      } else if (!settings.personalInfoCompleted) {
        unawaited(Get.offAll(() => const PersonalInfoScreen()));
      } else if (!settings.smsPermissionGranted) {
        unawaited(Get.offAll(() => const SmsPermissionScreen()));
      } else if (!settings.notificationPermissionGranted) {
        unawaited(Get.offAll(() => const NotificationPermissionScreen()));
      } else if (!settings.smsImportCompleted) {
        unawaited(Get.offAll(() => const SmsDataScreen()));
      } else {
        unawaited(Get.offAll(() => const NavigationMenu()));
      }
    } catch (e) {
      AppLogger.error('Error in splash navigation: $e');
      unawaited(Get.offAll(() => const OnboardingScreen())); // fallback
    }
  }
}

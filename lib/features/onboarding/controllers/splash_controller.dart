import 'dart:async';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:koin/data/local/repositories/settings_repository.dart';
import 'package:koin/features/onboarding/screens/onboarding/onboarding.dart';
import 'package:koin/features/onboarding/screens/permissions/notification_permission.dart';
import 'package:koin/features/onboarding/screens/permissions/sms_permission.dart';
import 'package:koin/features/onboarding/screens/personal_info/personal_info.dart';
import 'package:koin/features/onboarding/screens/sms_data/sms_data.dart';
import 'package:koin/navigation_menu.dart';
import 'package:koin/services/sms_engine/sms_listener_service.dart';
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

    // Small delay to ensure the database is ready
    await Future.delayed(const Duration(milliseconds: 100));

    await _checkAndNavigate();
  }

  Future<void> _checkAndNavigate() async {
    try {
      final settings = SettingsRepository.instance.settings.value;

      // Initialize SMS listener if processing is complete
      if (settings.smsProcessingCompleted && !SmsListenerService.isListening) {
        await SmsListenerService.initialize();
      }

      // Navigate based on completion status
      if (!settings.onboardingCompleted) {
        unawaited(Get.offAll(() => const OnboardingScreen()));
      } else if (!settings.personalInfoCompleted) {
        unawaited(Get.offAll(() => const PersonalInfoScreen()));
      } else if (!settings.smsContactGranted) {
        unawaited(Get.offAll(() => const SmsPermissionScreen()));
      } else if (!settings.notificationGranted) {
        unawaited(Get.offAll(() => const NotificationPermissionScreen()));
      } else if (!settings.smsProcessingCompleted) {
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

import 'dart:async';

import 'package:get/get.dart';
import 'package:koin/common/widgets/loaders.dart';
import 'package:koin/data/local/repositories/settings_repository.dart';
import 'package:koin/features/onboarding/screens/permissions/notification_permission.dart';
import 'package:koin/features/onboarding/screens/sms_data/sms_data.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionsController extends GetxController {
  static PermissionsController get instance => Get.find();

  /// SMS
  Future<void> requestSmsPermission() async {
    final settings = SettingsRepository.instance.settings.value;

    if (settings.smsContactGranted) {
      unawaited(Get.to(() => const NotificationPermissionScreen()));
      return;
    }

    final smsGranted = await _request(Permission.sms, 'SMS');
    if (!smsGranted) return;

    SettingsRepository.instance.settings.update((val) {
      val?.smsContactGranted = true;
    });
    await SettingsRepository.instance.save();

    unawaited(Get.to(() => const NotificationPermissionScreen()));
  }

  /// Notification
  Future<void> requestNotificationPermission() async {
    final settings = SettingsRepository.instance.settings.value;

    if (settings.notificationGranted) {
      unawaited(Get.offAll(() => const SmsDataScreen()));
      return;
    }

    final granted = await _request(Permission.notification, 'Notification');
    if (!granted) return;

    SettingsRepository.instance.settings.update((val) {
      val?.notificationGranted = true;
    });
    await SettingsRepository.instance.save();

    unawaited(Get.offAll(() => const SmsDataScreen()));
  }

  /// Common permission requester
  Future<bool> _request(Permission permission, String label) async {
    final status = await permission.status;
    if (status.isGranted) return true;

    final result = await permission.request();
    if (!result.isGranted) {
      KLoaders.errorSnackBar(
        title: 'Permission Denied',
        message: '$label permission is required to continue.',
      );
      return false;
    }

    return true;
  }
}

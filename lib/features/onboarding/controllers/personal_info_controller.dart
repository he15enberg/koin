import 'dart:async';

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:koin/data/local/repositories/settings_repository.dart';
import 'package:koin/features/onboarding/screens/permissions/sms_permission.dart';

class PersonalInfoController extends GetxController {
  static PersonalInfoController get instance => Get.find();

  final usernameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  Rx<File?> profileImageFile = Rx<File?>(null);

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      profileImageFile.value = File(pickedFile.path);
    }
  }

  Future<void> submit() async {
    if (formKey.currentState!.validate()) {
      final service = SettingsRepository.instance;

      // Update settings row
      service.settings.update((val) {
        val?.username = usernameController.text;
        val?.phoneNumber = phoneNumberController.text;
        val?.profileImagePath = profileImageFile.value?.path;
        val?.personalInfoCompleted = true;
      });

      await service.save();

      // Go to permissions screen
      unawaited(Get.offAll(() => const SmsPermissionScreen()));
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    phoneNumberController.dispose();
    super.onClose();
  }
}

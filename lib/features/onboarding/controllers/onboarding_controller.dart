import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:koin/data/local/repositories/settings_repository.dart';
import 'package:koin/features/onboarding/screens/personal_info/personal_info.dart';

class OnboardingController extends GetxController {
  static OnboardingController get instance => Get.find();

  final pageController = PageController();
  Rx<int> currentPageIndex = 0.obs;

  void updatePageIndicator(int index) {
    currentPageIndex.value = index;
  }

  void dotNavigationClick(int index) {
    currentPageIndex.value = index;
    pageController.jumpToPage(index);
  }

  Future<void> nextPage() async {
    if (currentPageIndex.value == 2) {
      SettingsRepository.instance.settings.update((val) {
        val?.onboardingCompleted = true;
      });

      await SettingsRepository.instance.save();
      unawaited(Get.offAll(() => const PersonalInfoScreen()));
    } else {
      int next = currentPageIndex.value + 1;
      pageController.jumpToPage(next);
    }
  }

  void skipPage() {
    currentPageIndex.value = 2;
    pageController.jumpToPage(2);
  }
}

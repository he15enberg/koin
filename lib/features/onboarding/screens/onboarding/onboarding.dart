import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koin/features/onboarding/controllers/onboarding_controller.dart';
import 'package:koin/features/onboarding/screens/onboarding/widgets/onboarding_navigation.dart';
import 'package:koin/features/onboarding/screens/onboarding/widgets/onboarding_next.dart';
import 'package:koin/features/onboarding/screens/onboarding/widgets/onboarding_page.dart';
import 'package:koin/utils/constants/image_strings.dart';
import 'package:koin/utils/constants/text_strings.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());
    return Scaffold(
      body: Stack(
        children: [
          ///Horizontal Scrolable Pages
          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updatePageIndicator,
            children: const [
              OnboardingPage(
                image: AppImages.onBoardingImage1,
                title: AppTexts.onBoardingTitle1,
                subTitle: AppTexts.onBoardingSubTitle1,
              ),
              OnboardingPage(
                image: AppImages.onBoardingImage2,
                title: AppTexts.onBoardingTitle2,
                subTitle: AppTexts.onBoardingSubTitle2,
              ),
              OnboardingPage(
                image: AppImages.onBoardingImage3,
                title: AppTexts.onBoardingTitle3,
                subTitle: AppTexts.onBoardingSubTitle3,
              ),
            ],
          ),

          ///Skip Button
          // const OnboardingSkip(),

          ///Dot Navigation SmootPageindicator
          const OnboardingDotNavigation(),

          ///Circular Button
          const OnboardingNextButton(),
        ],
      ),
    );
  }
}

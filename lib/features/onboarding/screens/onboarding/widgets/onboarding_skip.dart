import 'package:flutter/material.dart';
import 'package:koin/features/onboarding/controllers/onboarding_controller.dart';
import 'package:koin/utils/constants/colors.dart';
import 'package:koin/utils/constants/sizes.dart';
import 'package:koin/utils/device/device_utility.dart';

class OnboardingSkip extends StatelessWidget {
  const OnboardingSkip({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: DeviceUtils.getAppBarHeight(),
      right: AppSizes.defaultSpace,
      child: TextButton(
        onPressed: () => OnboardingController.instance.skipPage(),
        child: Text(
          'Skip',
          style: Theme.of(context).textTheme.bodyMedium!.apply(
            color: AppColors.primary,
            fontSizeFactor: 1.5,
          ),
        ),
      ),
    );
  }
}

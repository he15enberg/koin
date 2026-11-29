import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:koin/utils/constants/colors.dart';

class HelperFunctions {
  HelperFunctions._();

  static bool isDarkMode(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// Black on light theme, white on dark theme (or the reverse with [invert]).
  static Color getThemeModeColor({double opacity = 1, bool invert = false}) {
    final isDark = isDarkMode(Get.context!);
    final dark = invert ? !isDark : isDark;
    return (dark ? Colors.white : Colors.black).withValues(alpha: opacity);
  }

  static Color getPrimaryWithOpacity({double opacity = 1}) =>
      AppColors.primary.withValues(alpha: opacity);

  static double screenHeight() => MediaQuery.of(Get.context!).size.height;

  static double screenWidth() => MediaQuery.of(Get.context!).size.width;
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeviceUtils {
  DeviceUtils._();

  static void hideKeyboard(BuildContext context) =>
      FocusScope.of(context).requestFocus(FocusNode());

  static double getStatusBarHeight() => MediaQuery.of(Get.context!).padding.top;

  static double getBottomNavigationBarHeight() => kBottomNavigationBarHeight;

  static double getAppBarHeight() => kToolbarHeight;

  static double getKeyboardHeight() =>
      MediaQuery.of(Get.context!).viewInsets.bottom;
}

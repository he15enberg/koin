import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:koin/bootstrap.dart';
import 'package:koin/features/onboarding/controllers/splash_controller.dart';
import 'package:koin/utils/logging/logger.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    await AppBootstrap.init();
    Get.put(SplashController(), permanent: true);
  } catch (e, st) {
    AppLogger.error('App initialization failed', e, st);
  }

  runApp(const App());
}

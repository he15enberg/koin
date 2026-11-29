import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:koin/common/screens/bank_list_screen.dart';
import 'package:koin/common/widgets/dummy_screen.dart';
import 'package:koin/features/profile/controllers/profile_controller.dart';
import 'package:koin/features/profile/screens/preferences/preferences.dart';
import 'package:koin/features/profile/screens/widgets/profile_box.dart';
import 'package:koin/features/profile/screens/widgets/settings_listview.dart';
import 'package:koin/utils/constants/sizes.dart';
import 'package:koin/utils/helpers/helper_functions.dart';

final expenseTrackingSettings = [
  {
    'name': 'Preferences',
    'icon': Iconsax.setting_2,
    'widget': const PreferencesScreen(),
  },
  {
    'name': 'Weekly Summary',
    'icon': Iconsax.chart,
    'widget': const DummyScreen(),
  },
  {
    'name': 'Export Statement',
    'icon': Iconsax.export_2,
    'widget': const DummyScreen(),
  },
  {
    'name': 'Report Undetected SMS',
    'icon': Iconsax.sms_edit,
    'widget': const DummyScreen(),
  },
  {
    'name': 'Banks Available',
    'icon': Iconsax.bank,
    'widget': const BankListScreen(),
  },

  {
    'name': 'Help and FAQs',
    'icon': Iconsax.message_question,
    'widget': const DummyScreen(),
  },
];

const generalSettings = [
  {'name': 'Theme', 'icon': Iconsax.moon, 'widget': DummyScreen()},
  {'name': 'Rate Us', 'icon': Iconsax.star, 'widget': DummyScreen()},
  {
    'name': 'Invite Friends & Family',
    'icon': Iconsax.user_add,
    'widget': DummyScreen(),
  },
  {'name': 'Logout', 'icon': Iconsax.logout, 'widget': DummyScreen()},
  {'name': 'About Koin', 'icon': Iconsax.info_circle, 'widget': DummyScreen()},
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = HelperFunctions.isDarkMode(context);
    final profileController = ProfileController.instance;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.defaultSpace * 2,
            horizontal: 15,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header
              Text(
                'Profile',
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              /// Profile Box
              KProfileBox(profileController: profileController),

              /// Expense Tracking Section
              Text(
                'Expense Tracking',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              KSettingsListView(
                settings: expenseTrackingSettings,
                isDark: isDark,
              ),
              const SizedBox(height: 10),

              /// General Settings Section
              Text(
                'General Settings',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              KSettingsListView(settings: generalSettings, isDark: isDark),
            ],
          ),
        ),
      ),
    );
  }
}

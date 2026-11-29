import 'package:get/get.dart';

import '../repositories/settings_repository.dart';

/// App flags and profile, as one immutable value.
class AppSettings {
  const AppSettings({
    this.onboardingCompleted = false,
    this.personalInfoCompleted = false,
    this.smsPermissionGranted = false,
    this.notificationPermissionGranted = false,
    this.smsImportCompleted = false,
    this.userName,
    this.phoneNumber,
    this.profileImagePath,
  });

  final bool onboardingCompleted;
  final bool personalInfoCompleted;
  final bool smsPermissionGranted;
  final bool notificationPermissionGranted;
  final bool smsImportCompleted;
  final String? userName;
  final String? phoneNumber;
  final String? profileImagePath;

  static const _unset = Object();

  AppSettings copyWith({
    bool? onboardingCompleted,
    bool? personalInfoCompleted,
    bool? smsPermissionGranted,
    bool? notificationPermissionGranted,
    bool? smsImportCompleted,
    Object? userName = _unset,
    Object? phoneNumber = _unset,
    Object? profileImagePath = _unset,
  }) {
    T pick<T>(Object? v, T current) => identical(v, _unset) ? current : v as T;
    return AppSettings(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      personalInfoCompleted:
          personalInfoCompleted ?? this.personalInfoCompleted,
      smsPermissionGranted: smsPermissionGranted ?? this.smsPermissionGranted,
      notificationPermissionGranted:
          notificationPermissionGranted ?? this.notificationPermissionGranted,
      smsImportCompleted: smsImportCompleted ?? this.smsImportCompleted,
      userName: pick(userName, this.userName),
      phoneNumber: pick(phoneNumber, this.phoneNumber),
      profileImagePath: pick(profileImagePath, this.profileImagePath),
    );
  }
}

/// Holds [AppSettings] reactively for controllers and persists every change.
class SettingsService extends GetxService {
  SettingsService(this._repo);

  static SettingsService get instance => Get.find();

  final SettingsRepository _repo;
  final settings = const AppSettings().obs;

  AppSettings get value => settings.value;

  Future<SettingsService> load() async {
    settings.value = AppSettings(
      onboardingCompleted: await _repo.getBool(SettingKeys.onboardingCompleted),
      personalInfoCompleted: await _repo.getBool(
        SettingKeys.personalInfoCompleted,
      ),
      smsPermissionGranted: await _repo.getBool(
        SettingKeys.smsPermissionGranted,
      ),
      notificationPermissionGranted: await _repo.getBool(
        SettingKeys.notificationPermissionGranted,
      ),
      smsImportCompleted: await _repo.getBool(SettingKeys.smsImportCompleted),
      userName: await _repo.getString(SettingKeys.userName),
      phoneNumber: await _repo.getString(SettingKeys.phoneNumber),
      profileImagePath: await _repo.getString(SettingKeys.profileImagePath),
    );
    return this;
  }

  /// Applies [change] and saves the result.
  Future<void> update(AppSettings Function(AppSettings s) change) async {
    final s = change(settings.value);
    settings.value = s;
    await save(s);
  }

  Future<void> save(AppSettings s) async {
    await _repo.setBool(
      SettingKeys.onboardingCompleted,
      value: s.onboardingCompleted,
    );
    await _repo.setBool(
      SettingKeys.personalInfoCompleted,
      value: s.personalInfoCompleted,
    );
    await _repo.setBool(
      SettingKeys.smsPermissionGranted,
      value: s.smsPermissionGranted,
    );
    await _repo.setBool(
      SettingKeys.notificationPermissionGranted,
      value: s.notificationPermissionGranted,
    );
    await _repo.setBool(
      SettingKeys.smsImportCompleted,
      value: s.smsImportCompleted,
    );
    await _repo.setString(SettingKeys.userName, s.userName);
    await _repo.setString(SettingKeys.phoneNumber, s.phoneNumber);
    await _repo.setString(SettingKeys.profileImagePath, s.profileImagePath);
  }
}

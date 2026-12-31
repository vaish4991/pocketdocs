import 'package:pocketdocs/core/constants/app_constants.dart';

/// App preferences persisted in SQLite.
class SettingsModel {
  const SettingsModel({
    required this.id,
    required this.darkMode,
    required this.biometricEnabled,
    required this.autoLockEnabled,
    required this.autoLockDuration,
  });

  factory SettingsModel.defaults() {
    return const SettingsModel(
      id: 1,
      darkMode: false,
      biometricEnabled: false,
      autoLockEnabled: true,
      autoLockDuration: AppConstants.defaultAutoLockSeconds,
    );
  }

  final int id;
  final bool darkMode;
  final bool biometricEnabled;
  final bool autoLockEnabled;
  final int autoLockDuration;

  SettingsModel copyWith({
    int? id,
    bool? darkMode,
    bool? biometricEnabled,
    bool? autoLockEnabled,
    int? autoLockDuration,
  }) {
    return SettingsModel(
      id: id ?? this.id,
      darkMode: darkMode ?? this.darkMode,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoLockEnabled: autoLockEnabled ?? this.autoLockEnabled,
      autoLockDuration: autoLockDuration ?? this.autoLockDuration,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'dark_mode': darkMode ? 1 : 0,
      'biometric_enabled': biometricEnabled ? 1 : 0,
      'auto_lock_enabled': autoLockEnabled ? 1 : 0,
      'auto_lock_duration': autoLockDuration,
    };
  }

  factory SettingsModel.fromMap(Map<String, Object?> map) {
    return SettingsModel(
      id: map['id'] as int,
      darkMode: (map['dark_mode'] as int? ?? 0) == 1,
      biometricEnabled: (map['biometric_enabled'] as int? ?? 0) == 1,
      autoLockEnabled: (map['auto_lock_enabled'] as int? ?? 1) == 1,
      autoLockDuration: map['auto_lock_duration'] as int? ??
          AppConstants.defaultAutoLockSeconds,
    );
  }
}

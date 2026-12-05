import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../data/settings_local_data_source.dart';

const supportedLanguageCodes = ['en', 'ar'];

class SettingsState extends Equatable {
  const SettingsState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [locale, themeMode];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._local, {required Locale deviceLocale})
      : super(_initial(_local, deviceLocale));

  final SettingsLocalDataSource _local;

  /// Saved choice first, then the device language if we support it, else English.
  static SettingsState _initial(SettingsLocalDataSource local, Locale device) {
    final saved = local.languageCode;
    final code = supportedLanguageCodes.contains(saved)
        ? saved!
        : supportedLanguageCodes.contains(device.languageCode)
            ? device.languageCode
            : 'en';
    final theme = ThemeMode.values.asNameMap()[local.themeMode] ?? ThemeMode.system;
    return SettingsState(locale: Locale(code), themeMode: theme);
  }

  Future<void> setLanguage(String code) async {
    assert(supportedLanguageCodes.contains(code));
    emit(SettingsState(locale: Locale(code), themeMode: state.themeMode));
    await _local.saveLanguageCode(code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(SettingsState(locale: state.locale, themeMode: mode));
    await _local.saveThemeMode(mode.name);
  }
}

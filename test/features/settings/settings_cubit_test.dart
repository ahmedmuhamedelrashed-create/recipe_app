import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:recipe_app/features/settings/data/settings_local_data_source.dart';
import 'package:recipe_app/features/settings/presentation/cubit/settings_cubit.dart';

void main() {
  late Directory dir;
  late Box<String> box;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('settings_test');
    Hive.init(dir.path);
    box = await Hive.openBox<String>('settings');
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  SettingsCubit cubit(Locale device) =>
      SettingsCubit(SettingsLocalDataSource(box), deviceLocale: device);

  test('defaults to a supported device language, else English', () {
    expect(cubit(const Locale('ar', 'EG')).state.locale, const Locale('ar'));
    expect(cubit(const Locale('fr')).state.locale, const Locale('en'));
    expect(cubit(const Locale('en')).state.themeMode, ThemeMode.system);
  });

  test('choices persist across restarts and beat the device language', () async {
    final first = cubit(const Locale('en'));
    await first.setLanguage('ar');
    await first.setThemeMode(ThemeMode.dark);

    final second = cubit(const Locale('en'));
    expect(second.state.locale, const Locale('ar'));
    expect(second.state.themeMode, ThemeMode.dark);
  });
}

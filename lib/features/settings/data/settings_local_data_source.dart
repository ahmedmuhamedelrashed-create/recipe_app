import 'package:hive_ce/hive.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._box);

  final Box<String> _box;

  String? get languageCode => _box.get('locale');
  String? get themeMode => _box.get('themeMode');

  Future<void> saveLanguageCode(String code) => _box.put('locale', code);
  Future<void> saveThemeMode(String name) => _box.put('themeMode', name);
}

import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tempat menyimpan pilihan bahasa. Disimpan **per HP** (keputusan Fillian
/// 27 Des), bukan per akun — di web memakai LocalStorage browser.
abstract interface class LanguageStore {
  Future<AppLanguage> read();

  Future<void> write(AppLanguage language);
}

class SharedPreferencesLanguageStore implements LanguageStore {
  SharedPreferencesLanguageStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'app.language';

  final SharedPreferencesAsync _preferences;

  /// Penyimpanan tidak bisa dibaca (mis. mode privat) = ikut bahasa HP.
  @override
  Future<AppLanguage> read() async {
    try {
      return AppLanguage.fromName(await _preferences.getString(storageKey));
    } on Object {
      return AppLanguage.system;
    }
  }

  /// Gagal menyimpan tidak menghentikan app: bahasa tetap berganti untuk sesi ini.
  @override
  Future<void> write(AppLanguage language) async {
    try {
      await _preferences.setString(storageKey, language.name);
    } on Object {
      return;
    }
  }
}

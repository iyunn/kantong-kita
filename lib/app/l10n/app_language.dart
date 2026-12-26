import 'package:material_ui/material_ui.dart';

/// Pilihan bahasa user. Nama enum = nilai yang disimpan di HP
/// (`SharedPreferencesLanguageStore`). Jangan mengganti nama tanpa migrasi.
enum AppLanguage {
  /// Ikut bahasa HP (default — keputusan Fillian 27 Des).
  system,
  id,
  en;

  /// `null` = biarkan Flutter memakai bahasa HP lewat [resolveAppLocale].
  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.id => const Locale('id'),
    AppLanguage.en => const Locale('en'),
  };

  /// Nilai tersimpan yang rusak/tidak dikenal = [system].
  static AppLanguage fromName(String? name) => AppLanguage.values.firstWhere(
    (language) => language.name == name,
    orElse: () => AppLanguage.system,
  );
}

/// Aturan bahasa saat ikut HP (keputusan Fillian 27 Des): bahasa utama HP
/// Inggris → Inggris; bahasa lain (termasuk Indonesia) → Indonesia.
Locale resolveAppLocale(List<Locale>? preferred) {
  final primary = (preferred == null || preferred.isEmpty)
      ? null
      : preferred.first;
  return primary?.languageCode == 'en'
      ? const Locale('en')
      : const Locale('id');
}

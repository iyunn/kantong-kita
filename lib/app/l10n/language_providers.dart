import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/language_store.dart';

final languageStoreProvider = Provider<LanguageStore>(
  (ref) => SharedPreferencesLanguageStore(),
);

/// Dibaca sekali di `main` sebelum app tampil, lalu di-override di ProviderScope
/// agar layar pertama langsung memakai bahasa yang benar.
final initialLanguageProvider = Provider<AppLanguage>(
  (ref) => AppLanguage.system,
);

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);

class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.watch(initialLanguageProvider);

  /// Dipakai Pengaturan (Tahap 2a-4). Bahasa berganti langsung, lalu disimpan.
  Future<void> select(AppLanguage language) async {
    if (language == state) return;
    state = language;
    await ref.read(languageStoreProvider).write(language);
  }
}

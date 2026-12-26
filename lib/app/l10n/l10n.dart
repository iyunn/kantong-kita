import 'package:kantong_kita/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

export 'package:kantong_kita/l10n/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  /// Teks UI untuk bahasa aktif. Semua teks layar diambil dari sini (D-17).
  AppLocalizations get l10n => AppLocalizations.of(this);
}

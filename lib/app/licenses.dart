import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:kantong_kita/app/theme/app_typography.dart';

/// Lisensi font & ikon yang dibundel sendiri (STORE-COMPLIANCE X4). Lisensi
/// paket pub sudah otomatis masuk daftar lisensi Flutter.
const Map<String, String> fontLicenses = {
  AppTypography.spaceGrotesk: 'assets/fonts/space_grotesk/OFL.txt',
  AppTypography.plusJakartaSans: 'assets/fonts/plus_jakarta_sans/OFL.txt',
  phosphorIcons: 'assets/fonts/phosphor/LICENSE.txt',
};

const String phosphorIcons = 'Phosphor Icons';

/// Didaftarkan sekali di `main`; tampil di halaman lisensi (`showLicensePage`).
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: path) in fontLicenses.entries) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString(path));
    }
  });
}

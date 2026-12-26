import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:material_ui/material_ui.dart';

// Tahap 2a-1: tema mengikuti HP dengan preset bawaan. Pilihan user & profil
// tema (tersimpan) menyusul di Tahap 6a; provider ini nanti jadi Notifier.

final themeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

final lightThemeProvider = Provider<ThemeData>(
  (ref) => buildThemeData(ThemePreset.daylight.tokens),
);

final darkThemeProvider = Provider<ThemeData>(
  (ref) => buildThemeData(ThemePreset.midnight.tokens),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/app.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/l10n/language_store.dart';
import 'package:kantong_kita/app/licenses.dart';
import 'package:kantong_kita/app/router/in_app_back_history.dart';
import 'package:kantong_kita/core/config/app_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // Web: tombol kembali HP = kembali di dalam app, bukan riwayat browser.
  await useInAppBackHistory();

  final config = AppConfig.fromEnvironment();
  if (config == null) {
    runApp(const ConfigMissingApp());
    return;
  }

  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
  );

  // Bahasa dibaca sebelum layar pertama agar tidak berkedip ganti bahasa.
  final language = await SharedPreferencesLanguageStore().read();

  runApp(
    ProviderScope(
      overrides: [initialLanguageProvider.overrideWithValue(language)],
      child: const KantongKitaApp(),
    ),
  );
}

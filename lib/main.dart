import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/app.dart';
import 'package:kantong_kita/app/licenses.dart';
import 'package:kantong_kita/core/config/app_config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  final config = AppConfig.fromEnvironment();
  if (config == null) {
    runApp(const ConfigMissingApp());
    return;
  }

  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
  );

  runApp(const ProviderScope(child: KantongKitaApp()));
}

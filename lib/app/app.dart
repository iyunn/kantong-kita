import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/router/app_router.dart';
import 'package:kantong_kita/app/theme/theme_providers.dart';
import 'package:kantong_kita/app/theme/token_text_scale.dart';
import 'package:material_ui/material_ui.dart';

/// App setelah konfigurasi siap: tema token, bahasa, dan router (guard login
/// ada di `routerProvider`).
class KantongKitaApp extends ConsumerWidget {
  const KantongKitaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    return MaterialApp.router(
      routerConfig: ref.watch(appRouterConfigProvider),
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // Delegasi Material/Cupertino/Widgets dari material_ui (bukan
      // flutter_localizations) agar cocok dengan widget material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      theme: ref.watch(lightThemeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      themeMode: ref.watch(themeModeProvider),
      builder: (context, child) =>
          TokenTextScale(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// Ditampilkan bila aplikasi di-build tanpa `--dart-define-from-file=env/prod.json`.
/// Pesan untuk pengembang, sengaja tidak diterjemahkan (tidak pernah dilihat user).
class ConfigMissingApp extends StatelessWidget {
  const ConfigMissingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Konfigurasi belum diatur.\n'
              'Build dengan --dart-define-from-file=env/prod.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

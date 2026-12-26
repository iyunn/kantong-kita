import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/theme/theme_providers.dart';
import 'package:kantong_kita/app/theme/token_text_scale.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';

// Router go_router + navigasi bawah menyusul di Tahap 2a-4.

class KantongKitaApp extends ConsumerWidget {
  const KantongKitaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider);
    final language = ref.watch(languageProvider);

    return MaterialApp(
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
      home: user.when(
        data: (value) => value == null
            ? const SignInScreen()
            : HomePlaceholderScreen(user: value),
        loading: () => const _SplashScreen(),
        error: (_, _) => const SignInScreen(),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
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

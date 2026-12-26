import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/app/theme/theme_providers.dart';
import 'package:kantong_kita/app/theme/token_text_scale.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';

// Font (2a-2), l10n (2a-3), dan router go_router (2a-4) menyusul.

class KantongKitaApp extends ConsumerWidget {
  const KantongKitaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authUserProvider);

    return MaterialApp(
      title: 'Kantong Kita',
      debugShowCheckedModeBanner: false,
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

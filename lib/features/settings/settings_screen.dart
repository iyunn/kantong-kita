import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Pengaturan: bahasa (disimpan per HP — D-17) dan akun (keluar).
/// Tampilan & editor tema menyusul di Tahap 6a.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static Key languageKey(AppLanguage language) =>
      Key('settings.language.${language.name}');
  static const signOutKey = Key('settings.signOut');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final current = ref.watch(languageProvider);
    final isBusy = ref.watch(authControllerProvider).isLoading;
    final auth = ref.watch(authUserProvider);
    final email = auth.hasValue && !auth.hasError ? auth.value?.email : null;

    String languageLabel(AppLanguage language) => switch (language) {
      AppLanguage.system => l10n.languageSystem,
      AppLanguage.id => l10n.languageIndonesian,
      AppLanguage.en => l10n.languageEnglish,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _SectionLabel(l10n.settingsLanguage),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final language in AppLanguage.values)
                  ListTile(
                    key: languageKey(language),
                    selected: language == current,
                    title: Text(languageLabel(language)),
                    trailing: language == current
                        ? TokenIcon(AppIcon.check, color: colors.accent)
                        : null,
                    onTap: () =>
                        ref.read(languageProvider.notifier).select(language),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel(l10n.settingsAccount),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (email != null)
                  ListTile(
                    leading: TokenIcon(
                      AppIcon.lock,
                      color: colors.textSecondary,
                    ),
                    title: Text(email),
                  ),
                ListTile(
                  key: signOutKey,
                  enabled: !isBusy,
                  leading: TokenIcon(AppIcon.signOut, color: colors.danger),
                  title: Text(
                    l10n.signOut,
                    style: TextStyle(color: colors.danger),
                  ),
                  onTap: () =>
                      ref.read(authControllerProvider.notifier).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

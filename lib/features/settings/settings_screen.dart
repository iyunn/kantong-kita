import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/settings/application/settings_providers.dart';
import 'package:kantong_kita/features/settings/month_start_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Pengaturan: bahasa (disimpan per HP — D-17), awal bulan (per akun, di
/// server — Tahap 2d-2c-1) dan akun (keluar).
/// Tampilan & editor tema menyusul di Tahap 6a.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static Key languageKey(AppLanguage language) =>
      Key('settings.language.${language.name}');
  static const signOutKey = Key('settings.signOut');
  static const monthStartKey = Key('settings.monthStart');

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
                for (final language in AppLanguage.values) ...[
                  // Garis pemisah antar-opsi (revisi Fillian 29 Des).
                  if (language != AppLanguage.values.first)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colors.line,
                    ),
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
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel(l10n.settingsPeriod),
          const Card(clipBehavior: Clip.antiAlias, child: _MonthStartTile()),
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
                if (email != null)
                  Divider(height: 1, indent: 56, color: colors.line),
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

/// Tanggal mulai bulan: angka tanggal di kanan berwarna aksen, seperti
/// pilihan bahasa yang aktif (revisi Fillian 29 Des).
class _MonthStartTile extends ConsumerStatefulWidget {
  const _MonthStartTile();

  @override
  ConsumerState<_MonthStartTile> createState() => _MonthStartTileState();
}

class _MonthStartTileState extends ConsumerState<_MonthStartTile> {
  bool _saving = false;

  Future<void> _pick(int current) async {
    final picked = await showMonthStartSheet(context, current: current);
    if (picked == null || picked == current || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).setMonthStartDay(picked);
      ref.invalidate(monthStartDayProvider);
    } on RepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e.failure == RepositoryFailure.network
                  ? l10n.errorNetwork
                  : l10n.errorSaveFailed,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final day = ref.watch(monthStartDayProvider);
    final current = day.value;
    return ListTile(
      key: SettingsScreen.monthStartKey,
      enabled: current != null && !_saving,
      title: Text(l10n.settingsMonthStart),
      trailing: _saving
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : current == null
          ? (day.hasError
                ? IconButton(
                    tooltip: l10n.retry,
                    onPressed: () => ref.invalidate(monthStartDayProvider),
                    icon: const TokenIcon(AppIcon.warning),
                  )
                : null)
          : Text(
              '$current',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: colors.accent, fontWeight: FontWeight.w600),
            ),
      onTap: current == null ? null : () => _pick(current),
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

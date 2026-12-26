import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/features/settings/app_version.dart';
import 'package:material_ui/material_ui.dart';

/// Tentang: nama app, versi, dan daftar lisensi pihak ketiga (STORE-COMPLIANCE X4).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  static const licensesKey = Key('about.licenses');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final version = switch (ref.watch(appVersionProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
        children: [
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aboutTagline,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          if (version != null) ...[
            const SizedBox(height: 4),
            Text(
              l10n.aboutVersion(version),
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 24),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: licensesKey,
              leading: TokenIcon(AppIcon.receipt, color: colors.accent),
              title: Text(l10n.aboutLicenses),
              trailing: TokenIcon(
                AppIcon.chevronRight,
                color: colors.textSecondary,
              ),
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: version,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

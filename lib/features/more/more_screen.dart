import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:material_ui/material_ui.dart';

/// Layar Lainnya: kotak untuk fitur keuangan + daftar untuk Pengaturan &
/// Tentang (keputusan Fillian 27 Des).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static Key featureKey(MoreFeature feature) => Key('more.${feature.name}');
  static const settingsKey = Key('more.settings');
  static const aboutKey = Key('more.about');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    const features = MoreFeature.values;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: PullToRefresh(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var row = 0; row < features.length; row += 2) ...[
                if (row > 0) const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _FeatureTile(feature: features[row])),
                    const SizedBox(width: 12),
                    Expanded(
                      child: row + 1 < features.length
                          ? _FeatureTile(feature: features[row + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  l10n.moreSectionApp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _LinkTile(
                      key: settingsKey,
                      icon: AppIcon.settings,
                      label: l10n.settingsTitle,
                      onTap: () => context.go(AppRoutes.settings),
                    ),
                    Divider(indent: 56, color: tokens.colors.line),
                    _LinkTile(
                      key: aboutKey,
                      icon: AppIcon.info,
                      label: l10n.aboutTitle,
                      onTap: () => context.go(AppRoutes.about),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.feature});

  final MoreFeature feature;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Card(
      key: MoreScreen.featureKey(feature),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(feature.path),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TokenIcon(feature.icon, size: 28, color: tokens.colors.accent),
                const SizedBox(height: 12),
                Text(
                  feature.label(context.l10n),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return ListTile(
      leading: TokenIcon(icon, color: colors.accent),
      title: Text(label),
      trailing: TokenIcon(AppIcon.chevronRight, color: colors.textSecondary),
      onTap: onTap,
    );
  }
}

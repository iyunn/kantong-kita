import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman menu yang fiturnya belum dibuat: judul + ikon + "Segera hadir".
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.tab, super.key});

  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(tab.label(l10n))),
      body: PullToRefresh(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TokenIcon(
                tab.icon,
                size: 40,
                color: context.tokens.colors.textSecondary,
              ),
              const SizedBox(height: 12),
              Text(l10n.comingSoon, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

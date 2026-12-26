import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman menu yang fiturnya belum dibuat: judul + ikon + "Segera hadir".
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({required this.tab, super.key});

  final ShellTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(tab.label(l10n))),
      body: PullToRefresh(
        child: Center(
          child: EmptyState(icon: tab.icon, message: l10n.comingSoon),
        ),
      ),
    );
  }
}

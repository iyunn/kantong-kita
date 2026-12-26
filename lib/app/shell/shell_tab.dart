import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';

/// Menu di navigasi bawah (STYLEGUIDE §8). Urutan enum = urutan tampil;
/// [add] bukan halaman, tapi membuka sheet catat.
enum ShellTab {
  home(AppIcon.home),
  transactions(AppIcon.transactions),
  add(AppIcon.add),
  reports(AppIcon.reports),
  more(AppIcon.more);

  const ShellTab(this.icon);

  final AppIcon icon;

  String label(AppLocalizations l10n) => switch (this) {
    ShellTab.home => l10n.navHome,
    ShellTab.transactions => l10n.navTransactions,
    ShellTab.add => l10n.navAdd,
    ShellTab.reports => l10n.navReports,
    ShellTab.more => l10n.navMore,
  };

  /// Halaman (cabang router) untuk menu ini; `null` untuk [add].
  int? get branch => switch (this) {
    ShellTab.home => 0,
    ShellTab.transactions => 1,
    ShellTab.add => null,
    ShellTab.reports => 2,
    ShellTab.more => 3,
  };

  static ShellTab fromBranch(int branch) =>
      ShellTab.values.firstWhere((tab) => tab.branch == branch);
}

import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Kerangka app setelah masuk: halaman aktif + navigasi bawah.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static Key destinationKey(ShellTab tab) => Key('nav.${tab.name}');

  void _onSelected(BuildContext context, ShellTab tab) {
    final branch = tab.branch;
    if (branch == null) {
      // ＋ → langsung catat transaksi (Tahap 2d-1).
      context.push(AppRoutes.transactionNew).ignore();
      return;
    }
    // Ketuk menu yang sedang aktif = kembali ke halaman awal menu itu.
    navigationShell.goBranch(
      branch,
      initialLocation: branch == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = ShellTab.fromBranch(navigationShell.currentIndex);
    final home = ShellTab.home.branch!;
    // Tombol kembali HP di menu selain Beranda → ke Beranda dulu (kebiasaan
    // Android); di Beranda → keluar app (Fillian 28 Des). Halaman di atas
    // menu (form, sub-halaman) ditutup lebih dulu oleh router.
    return PopScope(
      canPop: navigationShell.currentIndex == home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(home);
      },
      child: Scaffold(
        body: navigationShell,
        // Tombol ＋ mengapung melewati garis atas navigasi bawah (revisi 27 Des).
        floatingActionButton: _AddButton(
          key: AppShell.destinationKey(ShellTab.add),
          onTap: () => _onSelected(context, ShellTab.add),
        ),
        floatingActionButtonLocation: const _AddButtonLocation(),
        bottomNavigationBar: AppNavBar(
          current: current,
          onSelected: (tab) => _onSelected(context, tab),
        ),
      ),
    );
  }
}

/// Navigasi bawah (STYLEGUIDE §8, revisi 27 Des): label selalu tampil di bawah
/// ikon; menu aktif = ikon isi + warna `navActive`, tanpa latar pil. Slot
/// tengah dikosongkan untuk tombol ＋ yang mengapung di atasnya (lihat
/// [AppShell]). Dibuat sendiri (bukan `NavigationBar`) agar posisi ikon &
/// label tetap dan label panjang tidak terpotong.
class AppNavBar extends StatelessWidget {
  const AppNavBar({required this.current, required this.onSelected, super.key});

  final ShellTab current;
  final ValueChanged<ShellTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.navBar,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            children: [
              for (final tab in ShellTab.values)
                Expanded(
                  child: tab == ShellTab.add
                      ? const SizedBox.shrink()
                      : _NavItem(
                          key: AppShell.destinationKey(tab),
                          tab: tab,
                          selected: tab == current,
                          onTap: () => onSelected(tab),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final ShellTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final color = selected ? colors.navActive : colors.navInactive;
    final label = tab.label(context.l10n);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: color,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TokenIcon(tab.icon, filled: selected, color: color, size: 24),
              const SizedBox(height: 4),
              // Label panjang (mis. "Transactions") mengecil, tidak terpotong.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, style: style),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ukuran tombol ＋ (lebih besar dari ikon menu agar menonjol).
const double _addButtonSize = 60;

/// Bagian tombol ＋ yang turun ke dalam navigasi bawah, dari tengahnya:
/// 0 = tepat di tengah garis (50% menonjol), 0,2 ≈ 30% menonjol di atas garis.
const double _addButtonSink = 0.2;

/// Posisi tombol ＋: tengah, menempel di garis atas navigasi bawah, sedikit
/// turun ([_addButtonSink]).
class _AddButtonLocation extends FloatingActionButtonLocation {
  const _AddButtonLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final docked = FloatingActionButtonLocation.centerDocked.getOffset(
      scaffoldGeometry,
    );
    return docked.translate(
      0,
      scaffoldGeometry.floatingActionButtonSize.height * _addButtonSink,
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return Semantics(
      button: true,
      label: context.l10n.navAdd,
      excludeSemantics: true,
      child: Material(
        color: colors.accent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: _addButtonSize,
            child: Center(
              child: TokenIcon(
                AppIcon.add,
                size: 28,
                color: colors.textOnAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

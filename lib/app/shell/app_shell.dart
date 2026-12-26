import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/shell/add_sheet.dart';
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
      unawaited(showAddSheet(context));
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
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavBar(
        current: current,
        onSelected: (tab) => _onSelected(context, tab),
      ),
    );
  }
}

/// Navigasi bawah (STYLEGUIDE §8, revisi 27 Des): label selalu tampil di bawah
/// ikon; menu aktif = ikon isi + warna `navActive`, tanpa latar pil; ＋ =
/// lingkaran `accent` di tengah. Dibuat sendiri (bukan `NavigationBar`) agar
/// posisi ikon & label tetap dan label panjang tidak terpotong.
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
                      ? _AddButton(
                          key: AppShell.destinationKey(tab),
                          onTap: () => onSelected(tab),
                        )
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

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    // heightFactor 1: setinggi tombolnya saja. Tanpa ini Center mengambil
    // tinggi maksimal dan navigasi bawah menutupi seluruh layar.
    return Center(
      heightFactor: 1,
      child: Semantics(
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
              dimension: 48,
              child: Center(
                child: TokenIcon(AppIcon.add, color: colors.textOnAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

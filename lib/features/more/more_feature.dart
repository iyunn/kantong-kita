import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';

/// Fitur keuangan di layar Lainnya (kotak — STYLEGUIDE §8). Kantong (2c-3) &
/// Kategori (2c-4) lebih dulu; lainnya "Segera hadir" sampai Tahap 3a (anggaran),
/// 3b (berulang), 3c (utang, target).
enum MoreFeature {
  pockets('pockets', AppIcon.wallet),
  categories('categories', AppIcon.category),
  budget('budget', AppIcon.budget),
  recurring('recurring', AppIcon.recurring),
  debts('debts', AppIcon.debt),
  goals('goals', AppIcon.goal);

  const MoreFeature(this.segment, this.icon);

  /// Bagian alamat di bawah `/more`.
  final String segment;
  final AppIcon icon;

  String get path => '${AppRoutes.more}/$segment';

  String label(AppLocalizations l10n) => switch (this) {
    MoreFeature.pockets => l10n.pocketsTitle,
    MoreFeature.categories => l10n.categoriesTitle,
    MoreFeature.budget => l10n.moreBudget,
    MoreFeature.recurring => l10n.moreRecurring,
    MoreFeature.debts => l10n.moreDebts,
    MoreFeature.goals => l10n.moreGoals,
  };
}

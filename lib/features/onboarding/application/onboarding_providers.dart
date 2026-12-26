import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/onboarding/data/supabase_onboarding_repository.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:kantong_kita/features/onboarding/domain/onboarding_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => SupabaseOnboardingRepository(Supabase.instance.client),
);

/// Grup bawaan (keputusan Fillian 27 Des) dalam bahasa aktif.
List<String> defaultGroupNames(AppLocalizations l10n) => [
  l10n.groupPersonal,
  l10n.groupSideBusiness,
];

/// Semua kategori bawaan dalam bahasa aktif; urutan per jenis mulai 0.
List<SeedCategory> defaultSeedCategories(AppLocalizations l10n) {
  final next = {for (final kind in CategoryKind.values) kind: 0};
  final seeds = <SeedCategory>[];
  for (final category in DefaultCategory.values) {
    final order = next[category.kind]!;
    next[category.kind] = order + 1;
    seeds.add((
      category: category,
      name: category.label(l10n),
      sortOrder: order,
    ));
  }
  return seeds;
}

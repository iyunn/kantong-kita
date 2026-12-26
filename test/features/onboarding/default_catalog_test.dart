import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_providers.dart';
import 'package:kantong_kita/features/onboarding/data/supabase_onboarding_repository.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final id = lookupAppLocalizations(const Locale('id'));
  final en = lookupAppLocalizations(const Locale('en'));

  test(
    '22 kategori bawaan: 16 pengeluaran, 6 pemasukan (disetujui 27 Des)',
    () {
      final kinds = DefaultCategory.values.map((c) => c.kind).toList();
      expect(kinds.where((k) => k == CategoryKind.expense), hasLength(16));
      expect(kinds.where((k) => k == CategoryKind.income), hasLength(6));
    },
  );

  test('system_key unik & sesuai aturan database; emoji valid', () {
    final keys = DefaultCategory.values.map((c) => c.systemKey).toSet();
    expect(keys, hasLength(DefaultCategory.values.length));
    final pattern = RegExp(r'^[a-z0-9_]{1,40}$');
    for (final category in DefaultCategory.values) {
      expect(
        pattern.hasMatch(category.systemKey),
        isTrue,
        reason: category.name,
      );
      expect(
        EmojiMarker.tryCreate(category.emoji),
        isNotNull,
        reason: category.name,
      );
      expect(DefaultCategory.bySystemKey(category.systemKey), category);
    }
  });

  test('nama tersedia dalam id & en', () {
    for (final category in DefaultCategory.values) {
      expect(category.label(id), isNotEmpty);
      expect(category.label(en), isNotEmpty);
    }
    expect(DefaultCategory.food.label(id), 'Makan & Minum');
    expect(DefaultCategory.food.label(en), 'Food & Drinks');
  });

  test('nama tampil: bawaan ikut bahasa app, buatan user apa adanya', () {
    const seeded = Category(
      id: 'c1',
      kind: CategoryKind.expense,
      name: 'Makan & Minum',
      systemKey: 'food',
    );
    const custom = Category(
      id: 'c2',
      kind: CategoryKind.expense,
      name: 'Maintenance Mobil',
    );
    expect(categoryDisplayName(seeded, en), 'Food & Drinks');
    expect(categoryDisplayName(custom, en), 'Maintenance Mobil');
  });

  test('grup bawaan: Pribadi + Usaha Sampingan', () {
    expect(defaultGroupNames(id), ['Pribadi', 'Usaha Sampingan']);
    expect(defaultGroupNames(en), ['Personal', 'Side Business']);
  });

  test('parameter seed_defaults: urutan per jenis mulai 0', () {
    final seeds = defaultSeedCategories(id);
    final params = seedDefaultsParams(
      groupNames: defaultGroupNames(id),
      categories: seeds,
    );
    expect(params['p_group_names'], ['Pribadi', 'Usaha Sampingan']);

    final rows = (params['p_categories']! as List).cast<Map<String, Object>>();
    expect(rows, hasLength(22));
    expect(rows.first, {
      'system_key': 'food',
      'kind': 'expense',
      'name': 'Makan & Minum',
      'icon': '🍜',
      'sort_order': 0,
    });
    final salary = rows.firstWhere((row) => row['system_key'] == 'salary');
    expect(salary['sort_order'], 0);
    final otherIncome = rows.firstWhere(
      (row) => row['system_key'] == 'other_income',
    );
    expect(otherIncome['sort_order'], 5);
  });
}

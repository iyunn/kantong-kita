import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/catalog_icons.dart';
import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:kantong_kita/core/marker/marker_labels.dart';

void main() {
  test('katalog: 63 ikon, nama & glyph unik, tiap bagian terisi', () {
    expect(CatalogIcon.values, hasLength(63));
    final codepoints = CatalogIcon.values.map((i) => i.regular.codePoint);
    expect(codepoints.toSet(), hasLength(63));
    for (final section in CatalogSection.values) {
      expect(CatalogIcon.inSection(section), isNotEmpty, reason: '$section');
    }
  });

  test('setiap gaya memakai font Phosphor yang sesuai & glyph yang sama', () {
    for (final icon in CatalogIcon.values) {
      final byStyle = {
        'thin': icon.thin,
        'light': icon.light,
        'regular': icon.regular,
        'bold': icon.bold,
      };
      for (final MapEntry(key: style, value: data) in byStyle.entries) {
        expect(data.fontFamily, CatalogIcon.fontFamilies[style]);
        expect(data.fontPackage, isNull);
        expect(data.codePoint, icon.regular.codePoint, reason: icon.name);
      }
    }
  });

  test('byName: nama tersimpan → ikon; tidak dikenal → null', () {
    expect(CatalogIcon.byName('car'), CatalogIcon.car);
    expect(CatalogIcon.byName('forkKnife'), CatalogIcon.forkKnife);
    expect(CatalogIcon.byName('tidak-ada'), isNull);
    expect(CatalogIcon.car.resolve(IconWeight.bold), CatalogIcon.car.bold);
  });

  test('setiap ikon & bagian punya label unik di id dan en', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final labels = CatalogIcon.values
          .map((icon) => catalogIconLabel(icon, l10n))
          .toList();
      expect(labels.every((label) => label.isNotEmpty), isTrue);
      expect(labels.toSet(), hasLength(labels.length), reason: '$locale');
      final sections = CatalogSection.values
          .map((section) => catalogSectionLabel(section, l10n))
          .toSet();
      expect(sections, hasLength(CatalogSection.values.length));
    }
  });
}

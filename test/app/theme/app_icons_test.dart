import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_shape.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('setiap AppIcon memakai font Phosphor yang sesuai gayanya', () {
    for (final icon in AppIcon.values) {
      final byStyle = {
        'thin': icon.thin,
        'light': icon.light,
        'regular': icon.regular,
        'bold': icon.bold,
        'fill': icon.fill,
      };
      for (final MapEntry(key: style, value: data) in byStyle.entries) {
        expect(
          data.fontFamily,
          AppIcon.fontFamilies[style],
          reason: '${icon.name} → $style',
        );
        expect(data.fontPackage, isNull, reason: icon.name);
      }
    }
  });

  test('resolve mengikuti ketebalan; filled selalu versi isi', () {
    const icon = AppIcon.home;
    expect(icon.resolve(IconWeight.thin), icon.thin);
    expect(icon.resolve(IconWeight.light), icon.light);
    expect(icon.resolve(IconWeight.regular), icon.regular);
    expect(icon.resolve(IconWeight.bold), icon.bold);
    expect(icon.resolve(IconWeight.thin, filled: true), icon.fill);
  });

  testWidgets('TokenIcon membaca token iconWeight', (tester) async {
    final tokens = ThemePreset.midnight.tokens.copyWith(
      shape: const AppShape(iconWeight: IconWeight.bold),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildThemeData(tokens),
        home: const Row(
          children: [
            TokenIcon(AppIcon.home, semanticLabel: 'Beranda'),
            TokenIcon(AppIcon.reports, filled: true),
          ],
        ),
      ),
    );

    final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect(icons[0].icon, AppIcon.home.bold);
    expect(icons[0].semanticLabel, 'Beranda');
    expect(icons[1].icon, AppIcon.reports.fill);
  });
}

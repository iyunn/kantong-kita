import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/catalog_icons.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_color_picker.dart';
import 'package:kantong_kita/core/marker/marker_picker.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:material_ui/material_ui.dart';

final _tokens = ThemePreset.midnight.tokens;

Widget _wrap(Widget child) => MaterialApp(
  theme: buildThemeData(_tokens),
  locale: const Locale('id'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: Center(child: child)),
);

final _sheetScrollable = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// Menggulir isi lembar seperti jari menyeret, sampai [target] benar-benar
/// bisa diketuk (bukan sekadar ada di pohon widget).
Future<void> _dragUntilTappable(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 40; i++) {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await tester.drag(_sheetScrollable, const Offset(0, -150));
    await tester.pumpAndSettle();
  }
  expect(target.hitTestable(), findsOneWidget);
}

/// Membuka pemilih lewat tombol; hasilnya ditaruh di [results].
Future<void> _openPicker(
  WidgetTester tester,
  List<MarkerChoice?> results, {
  Marker? current,
}) async {
  await tester.pumpWidget(
    _wrap(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              results.add(await showMarkerPicker(context, current: current)),
          child: const Text('buka'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('buka'));
  await tester.pumpAndSettle();
}

void main() {
  group('pemilih penanda', () {
    testWidgets('ketuk ikon → IconMarker', (tester) async {
      final results = <MarkerChoice?>[];
      await _openPicker(tester, results);
      expect(find.text('Penanda'), findsOneWidget);
      expect(find.text('Keuangan'), findsOneWidget);
      // Penanda kosong → tidak ada tombol hapus.
      expect(find.byKey(MarkerPickerSheet.removeKey), findsNothing);

      await tester.tap(find.byKey(MarkerPickerSheet.iconKey(CatalogIcon.bank)));
      await tester.pumpAndSettle();
      expect(results.single?.marker, const IconMarker('bank'));
    });

    testWidgets('lembar maks. 85% tinggi layar & isinya bisa digulir', (
      tester,
    ) async {
      await _openPicker(tester, <MarkerChoice?>[]);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final sheet = tester.getSize(find.byType(MarkerPickerSheet));
      expect(sheet.height, lessThanOrEqualTo(screen.height * 0.85 + 0.5));
      final position = tester.state<ScrollableState>(_sheetScrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('ikon lebih bawah bisa digulir & dipilih', (tester) async {
      final results = <MarkerChoice?>[];
      await _openPicker(tester, results);
      final car = find.byKey(MarkerPickerSheet.iconKey(CatalogIcon.car));
      await _dragUntilTappable(tester, car);
      await tester.tap(car);
      await tester.pumpAndSettle();
      expect(results.single?.marker, const IconMarker('car'));
    });

    testWidgets('emoji: tepat 1 emoji dipakai, selain itu error', (
      tester,
    ) async {
      final results = <MarkerChoice?>[];
      await _openPicker(tester, results);

      await tester.enterText(find.byKey(MarkerPickerSheet.emojiFieldKey), 'ab');
      await tester.tap(find.byKey(MarkerPickerSheet.useEmojiKey));
      await tester.pump();
      expect(find.text('Isi tepat 1 emoji'), findsOneWidget);
      expect(results, isEmpty);

      await tester.enterText(find.byKey(MarkerPickerSheet.emojiFieldKey), '🚗');
      await tester.pump();
      expect(find.text('Isi tepat 1 emoji'), findsNothing);
      await tester.tap(find.byKey(MarkerPickerSheet.useEmojiKey));
      await tester.pumpAndSettle();
      expect(results.single?.marker, EmojiMarker.tryCreate('🚗'));
    });

    testWidgets('penanda terisi: emoji terisi, bisa dihapus', (tester) async {
      final results = <MarkerChoice?>[];
      await _openPicker(tester, results, current: EmojiMarker.tryCreate('🛵'));
      expect(find.text('🛵'), findsOneWidget);
      final remove = find.byKey(MarkerPickerSheet.removeKey);
      await _dragUntilTappable(tester, remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(results, hasLength(1));
      expect(results.single, isNotNull);
      expect(results.single!.marker, isNull);
    });

    testWidgets('ditutup tanpa memilih → null', (tester) async {
      final results = <MarkerChoice?>[];
      await _openPicker(tester, results);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });
  });

  group('pilihan warna', () {
    testWidgets('13 pilihan; ketuk → onChanged; terpilih ditandai', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final changes = <ColorRole?>[];
      await tester.pumpWidget(
        _wrap(
          MarkerColorPicker(value: ColorRole.chart7, onChanged: changes.add),
        ),
      );
      expect(find.bySemanticsLabel('Tanpa warna'), findsOneWidget);
      expect(find.bySemanticsLabel('Cokelat'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(MarkerColorPicker.optionKey(null))),
        isSemantics(isSelected: false, isButton: true),
      );
      expect(
        tester.getSemantics(
          find.byKey(MarkerColorPicker.optionKey(ColorRole.chart7)),
        ),
        isSemantics(isSelected: true, isButton: true, label: 'Indigo'),
      );

      await tester.tap(
        find.byKey(MarkerColorPicker.optionKey(ColorRole.chart12)),
      );
      await tester.tap(find.byKey(MarkerColorPicker.optionKey(null)));
      expect(changes, [ColorRole.chart12, null]);
      semantics.dispose();
    });
  });

  group('MarkerView', () {
    testWidgets(
      'ikon katalog berwarna + latar tipis; tidak dikenal → cadangan',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                MarkerView(
                  marker: IconMarker('car'),
                  fallback: AppIcon.wallet,
                  color: ColorRole.chart3,
                ),
                MarkerView(
                  marker: IconMarker('hilang'),
                  fallback: AppIcon.bank,
                ),
              ],
            ),
          ),
        );
        final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
        expect(icons[0].icon, CatalogIcon.car.regular);
        expect(icons[0].color, _tokens.colors.chart[2]);
        expect(icons[1].icon, AppIcon.bank.regular);
        expect(icons[1].color, _tokens.colors.textSecondary);

        final boxes = tester
            .widgetList<Container>(find.byType(Container))
            .map((c) => (c.decoration as BoxDecoration?)?.color)
            .whereType<Color>()
            .toList();
        expect(
          boxes,
          contains(markerBackground(_tokens.colors, ColorRole.chart3)),
        );
        expect(boxes, contains(_tokens.colors.surfaceAlt));
      },
    );
  });
}

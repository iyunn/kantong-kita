import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/core/widgets/stat_tile.dart';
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

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

// Nominal dalam satuan terkecil (D-05): Rp25.000 = 2500000.
void main() {
  group('AmountText', () {
    testWidgets('pengeluaran: minus U+2212 + label pembaca layar', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const AmountText(2500000, kind: AmountKind.expense)),
      );
      expect(find.text('\u2212Rp25.000'), findsOneWidget);
      expect(find.bySemanticsLabel('Pengeluaran Rp25.000'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('daftar tidak berwarna, ringkasan berwarna', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              AmountText(850000000, kind: AmountKind.income),
              AmountText(320000000, kind: AmountKind.expense, colored: true),
            ],
          ),
        ),
      );
      expect(_colorOf(tester, '+Rp8.500.000'), isNot(_tokens.colors.income));
      expect(_colorOf(tester, '\u2212Rp3.200.000'), _tokens.colors.expense);
    });

    testWidgets('ringkas di layar, penuh untuk pembaca layar', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const AmountText(150000000, compact: true)),
      );
      expect(find.text('Rp1,5jt'), findsOneWidget);
      expect(find.bySemanticsLabel('Rp1.500.000'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('saldo negatif dibaca "Minus"', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(const AmountText.highlight(-5000000)));
      expect(find.text('\u2212Rp50.000'), findsOneWidget);
      expect(find.bySemanticsLabel('Minus Rp50.000'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('AppButton', () {
    testWidgets('semua jenis tampil & bisa ditekan', (tester) async {
      final taps = <AppButtonVariant>[];
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final variant in AppButtonVariant.values)
                AppButton(
                  label: variant.name,
                  variant: variant,
                  icon: AppIcon.check,
                  onPressed: () => taps.add(variant),
                ),
            ],
          ),
        ),
      );
      for (final variant in AppButtonVariant.values) {
        await tester.tap(find.text(variant.name));
      }
      expect(taps, AppButtonVariant.values);
    });

    testWidgets('loading: putaran tampil, tidak bisa ditekan', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          AppButton(label: 'Simpan', loading: true, onPressed: () => taps++),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Simpan'), findsNothing);
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      expect(taps, 0);
    });
  });

  testWidgets('EmptyState: pesan + tombol aksi', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          icon: AppIcon.empty,
          message: 'Belum ada transaksi',
          actionLabel: 'Catat',
          actionIcon: AppIcon.add,
          onAction: () => taps++,
        ),
      ),
    );
    expect(find.text('Belum ada transaksi'), findsOneWidget);
    await tester.tap(find.text('Catat'));
    expect(taps, 1);
  });

  testWidgets('StatTile: label + nominal berwarna sesuai jenis', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 160,
          child: StatTile(
            label: 'Masuk',
            amount: 850000000,
            kind: AmountKind.income,
            icon: AppIcon.income,
            compact: true,
          ),
        ),
      ),
    );
    expect(find.text('Masuk'), findsOneWidget);
    expect(_colorOf(tester, '+Rp8,5jt'), _tokens.colors.income);
  });
}

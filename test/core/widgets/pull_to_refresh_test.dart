import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tarik ke bawah memanggil onRefresh, walau isi pendek', (
    tester,
  ) async {
    var refreshed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildThemeData(ThemePreset.midnight.tokens),
        home: Scaffold(
          body: PullToRefresh(
            onRefresh: () async => refreshed++,
            child: const Center(child: Text('isi')),
          ),
        ),
      ),
    );

    await tester.fling(find.text('isi'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(refreshed, 1);
  });
}

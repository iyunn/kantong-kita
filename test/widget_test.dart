import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/main.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan nama', (tester) async {
    await tester.pumpWidget(const KantongKitaApp());

    expect(find.text('Kantong Kita'), findsOneWidget);
  });
}

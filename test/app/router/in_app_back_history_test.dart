import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/router/in_app_back_history.dart';
import 'package:material_ui/material_ui.dart';

/// Pengganti provider go_router: `go`/`push` = nilai baru + beri tahu;
/// refresh login = beri tahu tanpa nilai baru.
class _FakeGoProvider extends RouteInformationProvider with ChangeNotifier {
  _FakeGoProvider(this._value);

  RouteInformation _value;

  @override
  RouteInformation get value => _value;

  void go(String location) {
    _value = RouteInformation(uri: Uri.parse(location));
    notifyListeners();
  }

  void refresh() => notifyListeners();

  final List<RouteInformation> reports = [];

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) => reports.add(routeInformation);
}

void main() {
  late _FakeGoProvider inner;
  late InAppBackRouteInformationProvider provider;
  late int notified;

  setUp(() {
    inner = _FakeGoProvider(RouteInformation(uri: Uri.parse('/')));
    provider = InAppBackRouteInformationProvider(inner);
    notified = 0;
    provider.addListener(() => notified++);
  });

  tearDown(() => provider.dispose());

  test('awal = nilai go_router; go/push diteruskan ke Router', () {
    expect(provider.value.uri.path, '/');
    inner.go('/transaction/new');
    expect(provider.value.uri.path, '/transaction/new');
    expect(notified, 1);
  });

  test('laporan Router (mis. sesudah pop) tidak diteruskan ke browser', () {
    inner.go('/transaction/new');
    provider.routerReportsNewRouteInformation(
      RouteInformation(uri: Uri.parse('/transactions')),
    );
    expect(inner.reports, isEmpty);
    expect(provider.value.uri.path, '/transactions');
  });

  test('refresh login tidak membuka lagi halaman yang sudah ditutup', () {
    inner.go('/transaction/new');
    // Form ditutup → Router melaporkan lokasi daftar.
    provider.routerReportsNewRouteInformation(
      RouteInformation(uri: Uri.parse('/transactions')),
    );
    inner.refresh();
    expect(provider.value.uri.path, '/transactions');
    expect(notified, 2);

    // Navigasi baru tetap diikuti.
    inner.go('/more');
    expect(provider.value.uri.path, '/more');
  });
}

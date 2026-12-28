import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/router/in_app_back_history.dart';
import 'package:material_ui/material_ui.dart';

/// Status dari go/push (go_router memakai objek statusnya sendiri).
class _GoState {
  const _GoState();
}

/// Pengganti provider go_router + browser: mencatat entri riwayat yang
/// dibuat/diganti, dan bisa meniru tombol kembali browser.
class _FakeGoProvider extends RouteInformationProvider with ChangeNotifier {
  _FakeGoProvider(String location)
    : _value = RouteInformation(
        uri: Uri.parse(location),
        state: const _GoState(),
      );

  RouteInformation _value;

  /// Riwayat browser (path), terlama di depan.
  final List<String> history = [];

  @override
  RouteInformation get value => _value;

  void go(String location) {
    _value = RouteInformation(
      uri: Uri.parse(location),
      state: const _GoState(),
    );
    notifyListeners();
  }

  /// Tombol kembali browser: entri dibuang, go_router dipulihkan dari isi
  /// entri sebelumnya (Map hasil encode).
  void browserBack() {
    history.removeLast();
    _value = RouteInformation(
      uri: Uri.parse(history.last),
      state: const <String, Object?>{'restored': true},
    );
    notifyListeners();
  }

  void refresh() => notifyListeners();

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    final path = routeInformation.uri.path;
    if (type == RouteInformationReportingType.neglect && history.isNotEmpty) {
      history[history.length - 1] = path;
    } else if (history.isEmpty || history.last != path) {
      history.add(path);
    }
    _value = routeInformation;
  }
}

void main() {
  late _FakeGoProvider inner;
  late InAppBackRouteInformationProvider provider;
  late int backs;

  /// Router melaporkan lokasi (sesudah membangun halaman).
  void report(String location) => provider.routerReportsNewRouteInformation(
    RouteInformation(
      uri: Uri.parse(location),
      state: const <String, Object?>{'encoded': true},
    ),
  );

  /// Navigasi di app: go/push lalu laporan Router.
  void open(String location) {
    inner.go(location);
    report(location);
  }

  setUp(() {
    inner = _FakeGoProvider('/splash');
    backs = 0;
    provider = InAppBackRouteInformationProvider(
      inner,
      home: '/',
      tabRoots: const {'/', '/transactions', '/reports', '/more'},
      entryPages: const {'/splash', '/sign-in', '/onboarding'},
      historyBack: () {
        backs++;
        inner.browserBack();
      },
    );
    report('/splash');
    open('/'); // sesudah login: splash diganti Beranda
  });

  tearDown(() => provider.dispose());

  List<String> mirror() => [for (final uri in provider.entries) uri.path];

  test('halaman masuk diganti, tidak ditumpuk', () {
    expect(inner.history, ['/']);
    expect(mirror(), ['/']);
  });

  test('kasus Fillian: Edit kantong → Kantong → Lainnya → Beranda', () {
    open('/more');
    open('/more/pockets');
    open('/pocket/w1');
    expect(inner.history, ['/', '/more', '/more/pockets', '/pocket/w1']);

    // Tombol kembali HP tiga kali.
    for (final expected in ['/more/pockets', '/more', '/']) {
      inner.browserBack();
      report(expected); // Router membangun halaman yang dipulihkan
      expect(inner.value.uri.path, expected);
      expect(inner.history.last, expected);
    }
    expect(mirror(), ['/']);
    expect(backs, 0);
  });

  test('tutup halaman di app (← / Simpan) = mundur, bukan entri baru', () {
    open('/more');
    open('/more/categories');
    open('/category/fuel');
    // Simpan → form ditutup → Router melaporkan halaman sebelumnya.
    report('/more/categories');
    expect(backs, 1);
    expect(inner.history, ['/', '/more', '/more/categories']);

    open('/category/service');
    report('/more/categories');
    expect(backs, 2);
    expect(inner.history, ['/', '/more', '/more/categories']);

    // Satu kali kembali HP = daftar kategori → Lainnya (bukan form tadi).
    inner.browserBack();
    report('/more');
    expect(inner.history, ['/', '/more']);
    expect(mirror(), ['/', '/more']);
  });

  test('pindah antar-menu selain Beranda mengganti entri', () {
    open('/transactions');
    open('/reports');
    open('/more');
    expect(inner.history, ['/', '/more']);
    // Kembali dari menu mana pun → Beranda.
    inner.browserBack();
    report('/');
    expect(inner.history, ['/']);
  });

  test('ketuk Beranda dari menu lain = mundur (tidak menumpuk Beranda)', () {
    open('/transactions');
    inner.go('/');
    report('/');
    expect(backs, 1);
    expect(inner.history, ['/']);
  });

  test('refresh login tidak mengubah riwayat', () {
    open('/more');
    open('/more/pockets');
    inner.refresh();
    expect(mirror(), ['/', '/more', '/more/pockets']);
    expect(inner.history, ['/', '/more', '/more/pockets']);
  });

  test('pemberitahuan go_router diteruskan ke Router', () {
    var notified = 0;
    provider.addListener(() => notified++);
    inner.go('/transactions');
    expect(notified, 1);
    expect(provider.value.uri.path, '/transactions');
  });
}

import 'package:kantong_kita/app/router/browser_history_back.dart';
import 'package:material_ui/material_ui.dart';

/// Web (Fase 1): tombol kembali HP/browser = **kembali satu langkah di dalam
/// app**, seperti aplikasi Android (keputusan Fillian 28 Des, D-48).
///
/// Bawaan Router Flutter di web: setiap perpindahan — termasuk menutup
/// halaman (← / Simpan) — menjadi entri **baru** di riwayat browser, sehingga
/// tombol kembali menelusuri jejak (form yang sudah ditutup muncul lagi).
///
/// Provider ini membungkus provider go_router dan menjaga riwayat browser
/// **sama dengan tumpukan halaman** app:
/// - buka halaman → entri baru (seperti biasa, dari ketukan user);
/// - halaman ditutup di dalam app → `history.back()` (entri dibuang, bukan
///   ditambah);
/// - tombol kembali HP → browser mundur satu entri → go_router memulihkan
///   halaman sebelumnya dari entri itu;
/// - pindah antar-menu bawah (selain Beranda) dan halaman masuk (splash,
///   login, onboarding) **mengganti** entri, sehingga kembali dari menu mana
///   pun → Beranda → keluar app.
///
/// Catatan: pendekatan "riwayat satu entri" (percobaan pertama) gagal di
/// Chrome — entri yang dibuat ulang tanpa ketukan user dilewati tombol kembali,
/// sehingga kembali kedua langsung keluar app.
class InAppBackRouteInformationProvider extends RouteInformationProvider
    with ChangeNotifier {
  InAppBackRouteInformationProvider(
    this._inner, {
    required this.home,
    required this.tabRoots,
    required this.entryPages,
    void Function()? historyBack,
  }) : _historyBack = historyBack ?? browserHistoryBack,
       _seen = _inner.value {
    _entries.add(_inner.value.uri);
    _inner.addListener(_onInnerChanged);
  }

  final RouteInformationProvider _inner;
  final void Function() _historyBack;

  /// Halaman awal menu Beranda (`/`).
  final String home;

  /// Halaman awal setiap menu bawah, termasuk [home].
  final Set<String> tabRoots;

  /// Halaman masuk (splash, login, onboarding) — tidak ditumpuk.
  final Set<String> entryPages;

  /// Nilai provider go_router terakhir yang sudah diperiksa.
  RouteInformation _seen;

  /// Cermin entri riwayat browser milik app, terlama di depan.
  final List<Uri> _entries = [];

  /// Untuk test & debug.
  List<Uri> get entries => List.unmodifiable(_entries);

  @override
  RouteInformation get value => _inner.value;

  static bool _same(Uri a, Uri b) => a.path == b.path && a.query == b.query;

  bool _isTabRoot(Uri uri) => tabRoots.contains(uri.path);

  Uri? get _previous =>
      _entries.length >= 2 ? _entries[_entries.length - 2] : null;

  void _onInnerChanged() {
    final current = _inner.value;
    // Nilai dari browser (tombol kembali/maju) membawa isi entri riwayat yang
    // tersimpan (Map hasil encode go_router); nilai dari go/push membawa objek
    // status go_router. Pemberitahuan tanpa nilai baru = refresh login.
    if (!identical(current, _seen) && current.state is Map) {
      _syncFromBrowser(current.uri);
    }
    _seen = current;
    notifyListeners();
  }

  /// Browser pindah entri (tombol kembali/maju HP): sinkronkan cermin;
  /// go_router sendiri yang memulihkan halamannya.
  void _syncFromBrowser(Uri uri) {
    final previous = _previous;
    if (previous != null && _same(uri, previous)) {
      _entries.removeLast(); // kembali
    } else if (_entries.isEmpty || !_same(uri, _entries.last)) {
      _entries.add(uri); // maju / alamat diketik
    }
    // Sama dengan entri teratas = gema dari history.back() milik app sendiri.
  }

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    final uri = routeInformation.uri;
    final top = _entries.isEmpty ? null : _entries.last;
    final previous = _previous;

    // Sama dengan entri teratas: perbarui isinya saja.
    if (top != null && _same(uri, top)) {
      _inner.routerReportsNewRouteInformation(routeInformation, type: type);
      return;
    }

    // Halaman ditutup di dalam app (← / Simpan / ketuk Beranda dari menu
    // lain): mundur di riwayat browser, bukan menambah entri.
    if (previous != null && _same(uri, previous)) {
      _entries.removeLast();
      // Isi provider go_router diperbarui dulu (mengganti entri yang akan
      // dibuang), lalu browser mundur ke entri sebelumnya.
      _inner.routerReportsNewRouteInformation(
        routeInformation,
        type: RouteInformationReportingType.neglect,
      );
      _historyBack();
      return;
    }

    // Ganti entri (bukan tambah): halaman masuk, atau pindah antar-menu bawah
    // selain Beranda — kembali dari menu mana pun langsung ke Beranda.
    final replace =
        type == RouteInformationReportingType.neglect ||
        top == null ||
        entryPages.contains(top.path) ||
        entryPages.contains(uri.path) ||
        (_isTabRoot(uri) &&
            _isTabRoot(top) &&
            uri.path != home &&
            top.path != home);
    if (replace) {
      if (_entries.isEmpty) {
        _entries.add(uri);
      } else {
        _entries[_entries.length - 1] = uri;
      }
      _inner.routerReportsNewRouteInformation(
        routeInformation,
        type: RouteInformationReportingType.neglect,
      );
      return;
    }

    _entries.add(uri);
    _inner.routerReportsNewRouteInformation(
      routeInformation,
      type: RouteInformationReportingType.navigate,
    );
  }

  @override
  void dispose() {
    _inner.removeListener(_onInnerChanged);
    super.dispose();
  }
}

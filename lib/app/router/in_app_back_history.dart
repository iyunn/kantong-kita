import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:material_ui/material_ui.dart';

/// Web (Fase 1): tombol kembali HP/browser = **kembali satu langkah di dalam
/// app** seperti aplikasi Android — bukan menelusuri riwayat browser
/// (keputusan Fillian 28 Des).
///
/// Masalahnya: Router Flutter di web selalu melaporkan setiap perpindahan ke
/// riwayat browser — push **dan** pop menambah entri — sehingga tombol kembali
/// menelusuri jejak (form yang sudah ditutup muncul lagi). Perbaikannya dua
/// bagian:
/// 1. [useInAppBackHistory] dipanggil sebelum `runApp`: riwayat browser
///    "satu entri". Tombol kembali lalu dikirim Flutter sebagai `popRoute` →
///    halaman teratas ditutup; bila tak ada lagi yang bisa ditutup, browser
///    keluar dari app.
/// 2. [InAppBackRouteInformationProvider] membungkus provider go_router dan
///    **tidak** meneruskan laporan rute ke browser (yang akan mengembalikan
///    mode "banyak entri"). Akibatnya alamat di bilah browser tidak ikut
///    berubah — tidak masalah untuk app yang dipasang di layar utama HP.
Future<void> useInAppBackHistory() async {
  if (kIsWeb) await SystemNavigator.selectSingleEntryHistory();
}

/// Lihat [useInAppBackHistory].
class InAppBackRouteInformationProvider extends RouteInformationProvider
    with ChangeNotifier {
  InAppBackRouteInformationProvider(this._inner) : _seen = _inner.value {
    _inner.addListener(_onInnerChanged);
  }

  /// Provider bawaan go_router (`go`/`push` mengubah nilainya).
  final RouteInformationProvider _inner;

  /// Nilai [_inner] terakhir yang sudah diteruskan ke Router.
  RouteInformation _seen;

  /// Lokasi terakhir yang dilaporkan Router (mis. sesudah halaman ditutup).
  RouteInformation? _reported;

  @override
  RouteInformation get value => _reported ?? _inner.value;

  void _onInnerChanged() {
    // go/push mengganti nilai go_router → ikuti. Pemberitahuan tanpa nilai baru
    // (refresh saat status login berubah) → tetap di lokasi terakhir yang
    // dilaporkan Router; kalau tidak, halaman yang sudah ditutup bisa terbuka
    // lagi karena nilai go_router tidak ikut diperbarui saat pop.
    if (!identical(_inner.value, _seen)) {
      _seen = _inner.value;
      _reported = null;
    }
    notifyListeners();
  }

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    // Sengaja tidak diteruskan ke browser (lihat [useInAppBackHistory]).
    _reported = routeInformation;
  }

  @override
  void dispose() {
    _inner.removeListener(_onInnerChanged);
    super.dispose();
  }
}

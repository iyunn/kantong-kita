import 'package:kantong_kita/core/platform/reload_app_stub.dart'
    if (dart.library.js_interop) 'package:kantong_kita/core/platform/reload_app_web.dart'
    as platform;

/// Memuat ulang app. Di web (Fase 1) = muat ulang halaman, sehingga versi
/// terbaru dari Vercel ikut terambil; sesi login & pilihan bahasa tetap
/// (tersimpan di browser). Di platform lain belum melakukan apa-apa.
Future<void> reloadApp() async => platform.reloadApp();

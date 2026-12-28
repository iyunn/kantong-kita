// Mundur satu entri di riwayat browser (web); di luar web tidak melakukan
// apa-apa. Dipakai `InAppBackRouteInformationProvider` (D-48).
export 'browser_history_back_stub.dart'
    if (dart.library.js_interop) 'browser_history_back_web.dart';

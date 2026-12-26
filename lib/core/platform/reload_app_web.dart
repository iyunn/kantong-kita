import 'dart:js_interop';

@JS('location')
external _Location get _location;

extension type _Location(JSObject _) implements JSObject {
  external void reload();
}

/// Web: `location.reload()` — vercel.json menyetel no-cache, jadi file app
/// terbaru yang dimuat.
void reloadApp() => _location.reload();

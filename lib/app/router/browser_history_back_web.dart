import 'dart:js_interop';

@JS('window.history.back')
external void _historyBack();

/// `window.history.back()` — sama seperti menekan tombol kembali browser.
void browserHistoryBack() => _historyBack();

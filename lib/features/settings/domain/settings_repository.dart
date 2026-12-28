/// Pengaturan akun yang ikut tersimpan di server (`user_settings`), sehingga
/// sama di semua perangkat. Bahasa tetap per HP (D-17).
abstract interface class SettingsRepository {
  /// Tanggal mulai periode bulan (1–28, bawaan 1) — Tahap 2d-2c-1.
  Future<int> monthStartDay();

  Future<void> setMonthStartDay(int day);
}

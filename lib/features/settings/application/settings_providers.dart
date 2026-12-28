import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/settings/data/supabase_settings_repository.dart';
import 'package:kantong_kita/features/settings/domain/settings_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SupabaseSettingsRepository(Supabase.instance.client),
);

/// Tanggal mulai periode bulan (1–28) milik user yang sedang masuk; dimuat ulang
/// saat ganti akun. Gagal dimuat → layar memakai tanggal 1.
final monthStartDayProvider = FutureProvider<int>((ref) async {
  final auth = ref.watch(authUserProvider);
  final signedIn = auth.hasValue && !auth.hasError && auth.value != null;
  if (!signedIn) return 1;
  final day = await ref.watch(settingsRepositoryProvider).monthStartDay();
  return day.clamp(1, 28);
});

/// Awal bulan untuk layar: `null` = masih dimuat; gagal dimuat → 1 (bulan
/// kalender), agar daftar tetap bisa dibuka.
int? watchMonthStartDay(WidgetRef ref) {
  final day = ref.watch(monthStartDayProvider);
  return day.value ?? (day.hasError ? 1 : null);
}

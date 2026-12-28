import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/features/settings/domain/settings_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseSettingsRepository implements SettingsRepository {
  SupabaseSettingsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<int> monthStartDay() => guardRepository(() async {
    final row = await _client
        .from('user_settings')
        .select('month_start_day')
        .maybeSingle();
    return switch (row?['month_start_day']) {
      final int day => day,
      _ => 1,
    };
  });

  @override
  Future<void> setMonthStartDay(int day) => guardRepository(() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const RepositoryException(RepositoryFailure.forbidden);
    }
    await _client
        .from('user_settings')
        .update({'month_start_day': day})
        .eq('user_id', userId)
        .select('user_id')
        .single();
  });
}

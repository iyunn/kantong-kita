import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/features/onboarding/domain/onboarding_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<bool> isOnboarded() => guardRepository(() async {
    final row = await _client
        .from('user_settings')
        .select('onboarded_at')
        .maybeSingle();
    return row?['onboarded_at'] != null;
  });

  @override
  Future<void> seedDefaults({
    required List<String> groupNames,
    required List<SeedCategory> categories,
  }) => guardRepository(() async {
    await _client.rpc<void>(
      'seed_defaults',
      params: seedDefaultsParams(
        groupNames: groupNames,
        categories: categories,
      ),
    );
  });
}

/// Parameter RPC `seed_defaults` (migrasi 20261227000500).
Map<String, Object> seedDefaultsParams({
  required List<String> groupNames,
  required List<SeedCategory> categories,
}) => {
  'p_group_names': groupNames,
  'p_categories': [
    for (final seed in categories)
      {
        'system_key': seed.category.systemKey,
        'kind': seed.category.kind.name,
        'name': seed.name,
        'icon': seed.category.emoji,
        'sort_order': seed.sortOrder,
      },
  ],
};

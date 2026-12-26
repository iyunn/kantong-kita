import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';

/// Status onboarding & pembuatan data bawaan (Tahap 2c). Melempar
/// `RepositoryException` bila gagal.
abstract interface class OnboardingRepository {
  /// `true` bila data bawaan sudah pernah dibuat (`user_settings.onboarded_at`).
  Future<bool> isOnboarded();

  /// Sekali jalan & atomik di database (`seed_defaults`): grup bawaan +
  /// kategori bawaan, lalu mencatat onboarding. Aman dipanggil ulang.
  Future<void> seedDefaults({
    required List<String> groupNames,
    required List<SeedCategory> categories,
  });
}

/// Satu kategori bawaan dengan nama dalam bahasa aktif.
typedef SeedCategory = ({DefaultCategory category, String name, int sortOrder});

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_providers.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';

/// `true` bila user yang sedang masuk sudah melewati onboarding. `false` juga
/// untuk belum masuk (router tidak memakainya sebelum login).
final onboardingStatusProvider = FutureProvider<bool>((ref) async {
  final auth = ref.watch(authUserProvider);
  final signedIn = auth.hasValue && !auth.hasError && auth.value != null;
  if (!signedIn) return false;
  return ref.watch(onboardingRepositoryProvider).isOnboarded();
});

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);

/// Menyelesaikan onboarding: data bawaan (sekali jalan, D-41) lalu dompet
/// pertama (opsional) di grup bawaan pertama ("Pribadi"). Bila dompet gagal
/// dibuat, ulangi aman: data bawaan tidak dibuat dua kali.
class OnboardingController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// `true` bila berhasil (router lalu pindah ke Beranda).
  Future<bool> complete({
    required AppLocalizations l10n,
    WalletInput? firstWallet,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final groupNames = defaultGroupNames(l10n);
      await ref
          .read(onboardingRepositoryProvider)
          .seedDefaults(
            groupNames: groupNames,
            categories: defaultSeedCategories(l10n),
          );
      if (firstWallet != null) {
        final wallets = ref.read(walletRepositoryProvider);
        final groups = await wallets.groups();
        final personal =
            groups
                .where((group) => group.name == groupNames.first)
                .firstOrNull ??
            groups.firstOrNull;
        await wallets.createWallet(
          WalletInput(
            name: firstWallet.name,
            kind: firstWallet.kind,
            groupId: personal?.id,
            openingBalance: firstWallet.openingBalance,
            marker: firstWallet.marker,
          ),
        );
      }
    });
    if (state.hasError) return false;
    ref.invalidate(onboardingStatusProvider);
    return true;
  }
}

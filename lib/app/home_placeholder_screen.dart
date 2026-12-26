import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:material_ui/material_ui.dart';

// Sementara sampai Beranda dibuat (Tahap 2d). Tombol Keluar pindah ke
// Pengaturan di Tahap 2a-4b.

class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  static const signOutKey = Key('home.signOut');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final isBusy = ref.watch(authControllerProvider).isLoading;
    final auth = ref.watch(authUserProvider);
    final email = auth.hasValue && !auth.hasError ? auth.value?.email : null;

    return Scaffold(
      body: SafeArea(
        child: PullToRefresh(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.appTitle, style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(email ?? '', style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                OutlinedButton(
                  key: signOutKey,
                  onPressed: isBusy
                      ? null
                      : () =>
                            ref.read(authControllerProvider.notifier).signOut(),
                  child: Text(l10n.signOut),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

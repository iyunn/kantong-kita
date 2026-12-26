import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/wallets/data/supabase_wallet_repository.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Satu-satunya tempat yang membuat repository dompet. Di test di-override.
/// Provider data & aksi untuk layar dompet dibuat di Tahap 2c.
final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => SupabaseWalletRepository(Supabase.instance.client),
);

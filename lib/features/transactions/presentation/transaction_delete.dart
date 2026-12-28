import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Lama pesan "Dihapus · Urungkan" (keputusan Fillian 27 Des).
const transactionUndoDuration = Duration(seconds: 5);

/// Saldo kantong & daftar transaksi dimuat ulang sesudah transaksi
/// dicatat/diubah/dihapus/diurungkan (saldo dihitung database, D-15).
void refreshAfterTransactionChange(ProviderContainer container) => container
  ..invalidate(walletOverviewProvider)
  ..invalidate(monthTransactionsProvider)
  // Halaman per kantong (Tahap 2d-2b).
  ..invalidate(walletMonthTransactionsProvider)
  ..invalidate(walletBalanceOnProvider);

String transactionFailureText(AppLocalizations l10n, RepositoryException e) =>
    e.failure == RepositoryFailure.network
    ? l10n.errorNetwork
    : l10n.errorSaveFailed;

/// Hapus transaksi [id] (soft delete) lalu tampilkan "Transaksi dihapus ·
/// Urungkan" selama [transactionUndoDuration], tanpa dialog konfirmasi
/// (Tahap 2d-2a-2). Dipakai dari geser-hapus di daftar dan 🗑 di form ubah.
///
/// Memakai [ProviderContainer] & [ScaffoldMessengerState] yang diambil di
/// awal, sehingga Urungkan tetap jalan walau halaman pemanggil sudah ditutup.
/// `true` bila berhasil dihapus.
Future<bool> deleteTransactionWithUndo(BuildContext context, String id) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final repository = container.read(transactionRepositoryProvider);

  try {
    await repository.deleteTransaction(id);
  } on RepositoryException catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(transactionFailureText(l10n, error))),
      );
    return false;
  }
  refreshAfterTransactionChange(container);

  Future<void> undo() async {
    try {
      await repository.restoreTransaction(id);
      refreshAfterTransactionChange(container);
    } on RepositoryException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(transactionFailureText(l10n, error))),
        );
    }
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.transactionDeleted),
        duration: transactionUndoDuration,
        // Tetap hilang sendiri walau ada tombol aksi.
        persist: false,
        action: SnackBarAction(
          label: l10n.undoAction,
          onPressed: () => unawaited(undo()),
        ),
      ),
    );
  return true;
}

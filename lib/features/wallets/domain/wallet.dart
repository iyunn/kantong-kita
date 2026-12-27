import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/currency.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:material_ui/material_ui.dart';

/// Jenis dompet. Nama enum = nilai kolom `wallets.kind`.
enum WalletKind { cash, bank, ewallet, credit, other }

/// Dompet / rekening. Saldo tidak disimpan di sini: dibaca dari view saldo
/// (D-15, D-40) lewat repository.
@immutable
class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.kind,
    this.groupId,
    this.openingBalance = Money.zero,
    this.marker,
    this.colorToken,
    this.archived = false,
    this.includeInTotal = true,
    this.sortOrder = 0,
  });

  final String id;

  /// `null` = tanpa grup.
  final String? groupId;
  final String name;
  final WalletKind kind;
  final Money openingBalance;
  final Marker? marker;
  final String? colorToken;
  final bool archived;

  /// Ikut dijumlah ke total grup & total (D-40).
  final bool includeInTotal;
  final int sortOrder;

  Currency get currency => openingBalance.currency;

  @override
  bool operator ==(Object other) =>
      other is Wallet &&
      other.id == id &&
      other.groupId == groupId &&
      other.name == name &&
      other.kind == kind &&
      other.openingBalance == openingBalance &&
      other.marker == marker &&
      other.colorToken == colorToken &&
      other.archived == archived &&
      other.includeInTotal == includeInTotal &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    name,
    kind,
    openingBalance,
    marker,
    colorToken,
    archived,
    includeInTotal,
    sortOrder,
  );
}

/// Isian untuk membuat / mengubah dompet (tanpa id & status arsip).
@immutable
class WalletInput {
  const WalletInput({
    required this.name,
    required this.kind,
    this.groupId,
    this.openingBalance = Money.zero,
    this.marker,
    this.colorToken,
    this.includeInTotal,
  });

  final String name;
  final WalletKind kind;
  final String? groupId;
  final Money openingBalance;
  final Marker? marker;
  final String? colorToken;

  /// `null` = tidak diubah (dompet baru: ikut dijumlah, bawaan database).
  final bool? includeInTotal;
}

/// Saldo awal dari angka yang diketik user (selalu positif): kartu kredit
/// diisi sebagai **tagihan** dan disimpan minus, jenis lain plus (keputusan
/// Fillian 27 Des, Tahap 2c-3b).
Money openingBalanceFromInput(WalletKind kind, int enteredMinor) {
  final amount = enteredMinor.abs();
  return Money(kind == WalletKind.credit ? -amount : amount);
}

/// Saldo yang dihitung database (view `wallet_balances`, `balance_totals`).
typedef WalletBalances = Map<String, Money>;

import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/currency.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';

// Pemetaan baris Supabase ↔ model. Nama kolom = migrasi 20261227000100/000400.
// Baris yang tidak cocok (jenis/mata uang tidak dikenal) melempar → oleh
// guardRepository menjadi RepositoryFailure.unknown.

const walletGroupColumns = 'id, name, icon, color_token, sort_order';
const walletColumns =
    'id, group_id, name, kind, currency, opening_balance, icon, color_token, '
    'archived, include_in_total, sort_order';

typedef DbRow = Map<String, dynamic>;

WalletGroup walletGroupFromRow(DbRow row) => WalletGroup(
  id: row['id'] as String,
  name: row['name'] as String,
  marker: Marker.parse(row['icon'] as String?),
  colorToken: row['color_token'] as String?,
  sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, Object?> walletGroupToRow({
  required String name,
  Marker? marker,
  String? colorToken,
}) => {'name': name.trim(), 'icon': marker?.stored, 'color_token': colorToken};

Currency currencyFromCode(String code) {
  final currency = Currency.byCode(code);
  if (currency == null) {
    throw FormatException('Mata uang belum didukung (PRD Q4)', code);
  }
  return currency;
}

Wallet walletFromRow(DbRow row) {
  final currency = currencyFromCode(row['currency'] as String);
  return Wallet(
    id: row['id'] as String,
    groupId: row['group_id'] as String?,
    name: row['name'] as String,
    kind: WalletKind.values.byName(row['kind'] as String),
    openingBalance: Money((row['opening_balance'] as num).toInt(), currency),
    marker: Marker.parse(row['icon'] as String?),
    colorToken: row['color_token'] as String?,
    archived: row['archived'] as bool,
    includeInTotal: row['include_in_total'] as bool,
    sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
  );
}

Map<String, Object?> walletInputToRow(WalletInput input) => {
  'name': input.name.trim(),
  'kind': input.kind.name,
  'group_id': input.groupId,
  'currency': input.openingBalance.currency.code,
  'opening_balance': input.openingBalance.minor,
  'icon': input.marker?.stored,
  'color_token': input.colorToken,
  'include_in_total': ?input.includeInTotal,
};

/// Baris view `wallet_balances` → id dompet → saldo.
WalletBalances walletBalancesFromRows(List<DbRow> rows) => {
  for (final row in rows)
    row['wallet_id'] as String: Money(
      (row['balance'] as num).toInt(),
      currencyFromCode(row['currency'] as String),
    ),
};

/// Baris view `wallet_group_balances` → id grup → saldo. Grup tanpa dompet
/// yang ikut dijumlah (currency null) = Rp0.
Map<String, Money> groupBalancesFromRows(List<DbRow> rows) => {
  for (final row in rows)
    row['group_id'] as String: Money(
      (row['balance'] as num).toInt(),
      row['currency'] == null
          ? Currency.idr
          : currencyFromCode(row['currency'] as String),
    ),
};

/// Baris view `balance_totals` → total IDR (v1). Belum ada dompet = Rp0.
Money totalFromRows(List<DbRow> rows) {
  for (final row in rows) {
    if (row['currency'] == Currency.idr.code) {
      return Money((row['balance'] as num).toInt());
    }
  }
  return Money.zero;
}

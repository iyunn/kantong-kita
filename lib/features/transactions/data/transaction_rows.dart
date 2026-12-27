import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/wallets/data/wallet_rows.dart';

const transactionColumns =
    'id, type, amount, wallet_id, to_wallet_id, fee, category_id, '
    'occurred_on, occurred_at, note, affects_balance';

/// Baris `transactions` → [Transaction]. Mata uang mengikuti kantongnya; di
/// v1 hanya IDR (PRD Q4).
Transaction transactionFromRow(DbRow row) => Transaction(
  id: row['id'] as String,
  type: TransactionType.values.byName(row['type'] as String),
  amount: Money((row['amount'] as num).toInt()),
  walletId: row['wallet_id'] as String,
  toWalletId: row['to_wallet_id'] as String?,
  fee: Money((row['fee'] as num?)?.toInt() ?? 0),
  categoryId: row['category_id'] as String?,
  occurredOn: CalendarDate.parse(row['occurred_on'] as String),
  occurredAt: DateTime.parse(row['occurred_at'] as String),
  note: row['note'] as String?,
  affectsBalance: row['affects_balance'] as bool? ?? true,
);

/// [TransactionInput] → baris untuk `insert`. Catatan kosong disimpan `null`.
Map<String, Object?> transactionInputToRow(TransactionInput input) {
  final note = input.note?.trim();
  return {
    'type': input.type.name,
    'amount': input.amount.minor,
    'wallet_id': input.walletId,
    'to_wallet_id': input.toWalletId,
    'fee': input.fee.minor,
    'category_id': input.categoryId,
    'occurred_on': input.occurredOn.toIso(),
    'occurred_at': input.occurredAt.toUtc().toIso8601String(),
    'note': note == null || note.isEmpty ? null : note,
    'affects_balance': input.affectsBalance,
  };
}

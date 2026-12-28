import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_pad.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_delete.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AdjustBalanceKeys {
  static const sheet = Key('adjust.sheet');
  static const amount = Key('adjust.amount');
  static const info = Key('adjust.info');
  static const affectsBalance = Key('adjust.affectsBalance');
  static const error = Key('adjust.error');
}

/// "Sesuaikan saldo" (Tahap 2d-2b, D-46): user mengisi saldo sebenarnya di
/// rekening asli (kartu kredit: tagihan sebenarnya), app mencatat **selisihnya**
/// sebagai transaksi penyesuaian — dihitung ke saldo, atau hanya catatan.
/// Dibuka dari halaman kantong (ketuk saldo / tombol) dan form ubah kantong.
Future<void> showAdjustBalanceSheet(
  BuildContext context, {
  required Wallet wallet,
  required Money current,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _AdjustBalanceSheet(wallet: wallet, current: current),
);

class _AdjustBalanceSheet extends ConsumerStatefulWidget {
  const _AdjustBalanceSheet({required this.wallet, required this.current});

  final Wallet wallet;

  /// Saldo kantong di app saat ini.
  final Money current;

  @override
  ConsumerState<_AdjustBalanceSheet> createState() =>
      _AdjustBalanceSheetState();
}

class _AdjustBalanceSheetState extends ConsumerState<_AdjustBalanceSheet> {
  CalcExpression _value = const CalcExpression.empty();

  /// Keypad sudah disentuh.
  bool _touched = false;
  bool _affectsBalance = true;
  bool _busy = false;
  String? _error;

  bool get _isCredit => widget.wallet.kind == WalletKind.credit;

  /// Saldo sebenarnya dalam bentuk saldo (kartu kredit = tagihan, minus).
  Money? get _actual {
    final units = _value.evaluate();
    if (units == null) return null;
    final money = Money.units(units);
    return _isCredit ? -money : money;
  }

  Money? get _difference {
    final actual = _actual;
    if (!_touched || actual == null) return null;
    return adjustmentDifference(actual: actual, current: widget.current);
  }

  void _onChanged(CalcExpression value) => setState(() {
    _value = value;
    // Tombol apa pun = sudah mengisi (saldo sebenarnya 0 tetap sah).
    _touched = true;
    _error = null;
  });

  Future<void> _save() async {
    if (_busy) return;
    final l10n = context.l10n;
    final actual = _actual;
    if (!_touched) {
      setState(() => _error = l10n.transactionAmountRequired);
      return;
    }
    if (actual == null) {
      setState(() => _error = l10n.amountInvalid);
      return;
    }
    final difference = adjustmentDifference(
      actual: actual,
      current: widget.current,
    );
    if (difference.isZero) {
      setState(() => _error = l10n.transactionAdjustmentSame);
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final now = DateTime.now();
    final today = CalendarDate.fromDateTime(now);
    setState(() => _busy = true);
    try {
      await container
          .read(transactionRepositoryProvider)
          .createTransaction(
            TransactionInput(
              type: TransactionType.adjustment,
              amount: difference,
              walletId: widget.wallet.id,
              occurredOn: today,
              occurredAt: occurredAtWithTime(today, now.hour, now.minute),
              affectsBalance: _affectsBalance,
            ),
          );
    } on RepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = transactionFailureText(l10n, error);
        });
      }
      return;
    }
    refreshAfterTransactionChange(container);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final difference = _difference;
    final actual = _actual;

    return Column(
      key: AdjustBalanceKeys.sheet,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.walletAdjustAction} · ${widget.wallet.name}',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isCredit
                    ? l10n.transactionActualBillLabel
                    : l10n.transactionActualBalanceLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AmountText(
                  (actual ?? Money.zero).minor,
                  key: AdjustBalanceKeys.amount,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _touched ? null : tokens.colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                difference == null
                    ? l10n.walletAdjustCurrent(
                        formatRupiah(widget.current.minor),
                      )
                    : l10n.transactionAdjustmentInfo(
                        formatRupiah(widget.current.minor),
                        formatRupiah(difference.minor, withPlus: true),
                      ),
                key: AdjustBalanceKeys.info,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
              SwitchListTile(
                key: AdjustBalanceKeys.affectsBalance,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.transactionAffectsBalanceLabel),
                subtitle: Text(l10n.transactionAffectsBalanceHelper),
                value: _affectsBalance,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _affectsBalance = value),
              ),
              if (_error case final error?)
                Text(
                  error,
                  key: AdjustBalanceKeys.error,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.colors.danger,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: AmountPad.minHeight + 40,
          child: AmountPad(
            value: _value,
            onChanged: _onChanged,
            onSubmit: _save,
            saving: _busy,
          ),
        ),
      ],
    );
  }
}

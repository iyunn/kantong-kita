import 'package:intl/intl.dart' show DateFormat;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:material_ui/material_ui.dart';

/// "Desember 2026" — nama periode = bulan akhirnya (Tahap 2d-2c-1).
String periodName(BuildContext context, TransactionMonth month) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMM(locale).format(DateTime(month.year, month.month));
}

/// "28 Nov – 27 Des".
String periodRange(BuildContext context, TransactionMonth month) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final format = DateFormat.MMMd(locale);
  String day(DateTime d) => format.format(d);
  return context.l10n.periodRange(
    day(DateTime(month.first.year, month.first.month, month.first.day)),
    day(DateTime(month.last.year, month.last.month, month.last.day)),
  );
}

import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';

/// Ikon cadangan per jenis kantong (dipakai bila kantong tanpa penanda).
AppIcon walletKindIcon(WalletKind kind) => switch (kind) {
  WalletKind.cash => AppIcon.cash,
  WalletKind.bank => AppIcon.bank,
  WalletKind.ewallet => AppIcon.eWallet,
  WalletKind.credit => AppIcon.card,
  WalletKind.other => AppIcon.wallet,
};

/// Nama jenis kantong dalam bahasa aktif.
String walletKindLabel(WalletKind kind, AppLocalizations l10n) =>
    switch (kind) {
      WalletKind.cash => l10n.walletKindCash,
      WalletKind.bank => l10n.walletKindBank,
      WalletKind.ewallet => l10n.walletKindEwallet,
      WalletKind.credit => l10n.walletKindCredit,
      WalletKind.other => l10n.walletKindOther,
    };

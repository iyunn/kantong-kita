import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_parse.dart';
import 'package:kantong_kita/core/money/rupiah_input_formatter.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_controller.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// Layar pertama setelah login bila belum onboarding (keputusan Fillian 27 Des):
/// kantong pertama (nama, jenis, saldo awal) atau Lewati. Istilah UI = "kantong"
/// (kode & database tetap `wallet`).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const nameKey = Key('onboarding.name');
  static const balanceKey = Key('onboarding.balance');
  static const startKey = Key('onboarding.start');
  static const skipKey = Key('onboarding.skip');
  static Key kindKey(WalletKind kind) => Key('onboarding.kind.${kind.name}');

  /// Jenis yang ditawarkan saat onboarding (jenis lain di layar Dompet).
  static const kinds = [WalletKind.cash, WalletKind.bank, WalletKind.ewallet];

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _name;
  final _balance = TextEditingController();
  var _kind = WalletKind.cash;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nama bawaan mengikuti bahasa app; diisi sekali saja.
    _name ??= TextEditingController(
      text: context.l10n.onboardingWalletNameDefault,
    );
  }

  @override
  void dispose() {
    _name?.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    // Validator sudah menolak teks yang tidak terbaca; kosong / "0" = Rp0.
    final minor = parseRupiahInput(_balance.text) ?? 0;
    await ref
        .read(onboardingControllerProvider.notifier)
        .complete(
          l10n: context.l10n,
          firstWallet: WalletInput(
            name: _name!.text,
            kind: _kind,
            openingBalance: Money(minor),
          ),
        );
  }

  Future<void> _skip() => ref
      .read(onboardingControllerProvider.notifier)
      .complete(l10n: context.l10n)
      .then((_) {});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final action = ref.watch(onboardingControllerProvider);
    final busy = action.isLoading;
    final errorText = action.hasError ? _messageFor(action.error, l10n) : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.onboardingTitle, style: textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(l10n.onboardingSubtitle, style: textTheme.bodySmall),
                    const SizedBox(height: 32),
                    TextFormField(
                      key: OnboardingScreen.nameKey,
                      controller: _name,
                      enabled: !busy,
                      textInputAction: TextInputAction.next,
                      maxLength: 40,
                      decoration: InputDecoration(
                        labelText: l10n.walletNameLabel,
                        counterText: '',
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? l10n.walletNameRequired
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final kind in OnboardingScreen.kinds)
                          ChoiceChip(
                            key: OnboardingScreen.kindKey(kind),
                            label: Text(walletKindLabel(kind, l10n)),
                            selected: _kind == kind,
                            onSelected: busy
                                ? null
                                : (_) => setState(() => _kind = kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: OnboardingScreen.balanceKey,
                      controller: _balance,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: const [RupiahInputFormatter()],
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.openingBalanceLabel,
                        prefixText: 'Rp ',
                        hintText: '0',
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty || text == '0') return null;
                        return parseRupiahInput(text) == null
                            ? l10n.amountInvalid
                            : null;
                      },
                      onFieldSubmitted: (_) => unawaited(_start()),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        errorText,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    AppButton(
                      key: OnboardingScreen.startKey,
                      label: l10n.onboardingStart,
                      loading: busy,
                      onPressed: _start,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      key: OnboardingScreen.skipKey,
                      label: l10n.onboardingSkip,
                      variant: AppButtonVariant.ghost,
                      onPressed: busy ? null : _skip,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nama jenis dompet dalam bahasa aktif.
String walletKindLabel(WalletKind kind, AppLocalizations l10n) =>
    switch (kind) {
      WalletKind.cash => l10n.walletKindCash,
      WalletKind.bank => l10n.walletKindBank,
      WalletKind.ewallet => l10n.walletKindEwallet,
      WalletKind.credit => l10n.walletKindCredit,
      WalletKind.other => l10n.walletKindOther,
    };

String _messageFor(Object? error, AppLocalizations l10n) =>
    error is RepositoryException && error.failure == RepositoryFailure.network
    ? l10n.errorNetwork
    : l10n.errorSaveFailed;

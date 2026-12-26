import 'package:flutter/services.dart' show TextInput;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:material_ui/material_ui.dart';

/// Layar masuk (Fase 1: email + password, akun dibuat lewat dashboard — D-32).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  static const emailFieldKey = Key('signIn.email');
  static const passwordFieldKey = Key('signIn.password');
  static const submitKey = Key('signIn.submit');

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    TextInput.finishAutofillContext();
    await ref
        .read(authControllerProvider.notifier)
        .signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(authControllerProvider);
    final isLoading = action.isLoading;
    final l10n = context.l10n;
    final errorText = action.hasError ? _messageFor(action.error, l10n) : null;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.appTitle, style: textTheme.headlineMedium),
                      const SizedBox(height: 32),
                      TextFormField(
                        key: SignInScreen.emailFieldKey,
                        controller: _email,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.signInEmailLabel,
                        ),
                        validator: (value) => _validateEmail(value, l10n),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: SignInScreen.passwordFieldKey,
                        controller: _password,
                        enabled: !isLoading,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        decoration: InputDecoration(
                          labelText: l10n.signInPasswordLabel,
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? l10n.signInShowPassword
                                : l10n.signInHidePassword,
                            icon: TokenIcon(
                              _obscurePassword ? AppIcon.show : AppIcon.hide,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (value) => (value == null || value.isEmpty)
                            ? l10n.signInPasswordRequired
                            : null,
                        onFieldSubmitted: (_) => _submit(),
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
                      const SizedBox(height: 24),
                      FilledButton(
                        key: SignInScreen.submitKey,
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.signInSubmit),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _validateEmail(String? value, AppLocalizations l10n) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return l10n.signInEmailRequired;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return l10n.signInEmailInvalid;
  }
  return null;
}

String _messageFor(Object? error, AppLocalizations l10n) {
  final failure = error is SignInException
      ? error.failure
      : SignInFailure.unknown;
  return switch (failure) {
    SignInFailure.invalidCredentials => l10n.signInErrorInvalidCredentials,
    SignInFailure.emailNotConfirmed => l10n.signInErrorEmailNotConfirmed,
    SignInFailure.rateLimited => l10n.signInErrorRateLimited,
    SignInFailure.network => l10n.signInErrorNetwork,
    SignInFailure.unknown => l10n.signInErrorUnknown,
  };
}

import 'package:flutter/services.dart' show TextInput;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:material_ui/material_ui.dart';

// L10N(2a): teks masih hardcoded bahasa Indonesia; dipindah ke ARB id/en di Tahap 2a.
// TEMA(2a): tampilan masih tema bawaan; diganti token desain di Tahap 2a.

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
    final errorText = action.hasError ? _messageFor(action.error) : null;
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
                      Text('Kantong Kita', style: textTheme.headlineMedium),
                      const SizedBox(height: 32),
                      TextFormField(
                        key: SignInScreen.emailFieldKey,
                        controller: _email,
                        enabled: !isLoading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: _validateEmail,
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
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Tampilkan password'
                                : 'Sembunyikan password',
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Password belum diisi'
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
                            : const Text('Masuk'),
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

String? _validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email belum diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Format email tidak valid';
  }
  return null;
}

String _messageFor(Object? error) {
  final failure = error is SignInException
      ? error.failure
      : SignInFailure.unknown;
  return switch (failure) {
    SignInFailure.invalidCredentials => 'Email atau password salah',
    SignInFailure.emailNotConfirmed => 'Email belum dikonfirmasi',
    SignInFailure.rateLimited => 'Terlalu banyak percobaan. Tunggu sebentar.',
    SignInFailure.network => 'Tidak ada koneksi. Coba lagi.',
    SignInFailure.unknown => 'Gagal masuk. Coba lagi.',
  };
}

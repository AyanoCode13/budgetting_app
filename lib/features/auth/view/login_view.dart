import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../config/env.dart';
import '../../../l10n/app_localizations.dart';
import '../view_model/auth_view_model.dart';
import 'google_web_button.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  var _isSignUp = false;
  var _submitting = false;
  var _googleReady = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && Env.isGoogleConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await ref.read(authViewModelProvider.notifier).ensureGoogleInitialized();
        if (mounted) setState(() => _googleReady = true);
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final vm = ref.read(authViewModelProvider.notifier);
    if (_isSignUp) {
      await vm.signUp(
        email: _email.text.trim(),
        password: _password.text,
        name: _name.text.trim(),
      );
    } else {
      await vm.signIn(
        email: _email.text.trim(),
        password: _password.text,
      );
    }
    if (mounted) setState(() => _submitting = false);
  }

  Future<void> _submitGoogle() async {
    setState(() => _submitting = true);
    await ref.read(authViewModelProvider.notifier).signInWithGoogle();
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authViewModelProvider);
    final error = auth.hasError ? auth.error : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 32),
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.loginSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                if (!Env.isConfigured) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.neonNotConfigured,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                const SizedBox(height: 28),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_isSignUp) ...[
                        TextFormField(
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: l10n.name,
                            border: const OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? l10n.nameRequired
                                  : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          labelText: l10n.email,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (!value.contains('@') || !value.contains('.')) {
                            return l10n.emailInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: [
                          _isSignUp
                              ? AutofillHints.newPassword
                              : AutofillHints.password,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.password,
                          border: const OutlineInputBorder(),
                        ),
                        onFieldSubmitted: (_) => _submitEmail(),
                        validator: (v) =>
                            (v == null || v.length < 8)
                                ? l10n.passwordTooShort
                                : null,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _submitting || !Env.isConfigured
                            ? null
                            : _submitEmail,
                        child: Text(
                          _isSignUp ? l10n.createAccount : l10n.signIn,
                        ),
                      ),
                      TextButton(
                        onPressed: _submitting
                            ? null
                            : () => setState(() => _isSignUp = !_isSignUp),
                        child: Text(
                          _isSignUp ? l10n.signIn : l10n.signUp,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l10n.orContinueWith),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                if (kIsWeb &&
                    _googleReady &&
                    !GoogleSignIn.instance.supportsAuthenticate())
                  Center(child: googleWebSignInButton())
                else
                  OutlinedButton.icon(
                    onPressed:
                        _submitting || !Env.isConfigured ? null : _submitGoogle,
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: Text(l10n.continueWithGoogle),
                  ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    error.toString(),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                if (_submitting || auth.isLoading) ...[
                  const SizedBox(height: 24),
                  const Center(child: CircularProgressIndicator()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

part of 'sign_in_screen.dart';

/// Registration screen of UC-003 A1 (FR-015), opened from [SignInScreen].
/// Registering does not sign the player in: on success it closes and hands
/// the new account's email back to sign-in.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.createViewModel});

  final RegisterViewModel Function() createViewModel;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final RegisterViewModel _vm;
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final TextEditingController _displayName = TextEditingController();

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
  }

  @override
  void dispose() {
    _vm.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _displayName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await _vm.submit(
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirmPassword.text,
      displayName: _displayName.text,
    );
    final email = _vm.registeredEmail;
    if (!mounted || email == null) return;
    Navigator.of(context).pop(email);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final text = context.l10n;
      final form = _vm.state;
      final formError = form.formError;
      return Scaffold(
        appBar: AppBar(backgroundColor: _paper, foregroundColor: _ink),
        body: _AuthPage(
          children: [
            _AuthTitle(text.auth_registerTitle),
            const SizedBox(height: 22),
            _AuthTextField(
              fieldKey: const Key('register-email'),
              controller: _email,
              label: text.auth_emailLabel,
              error: form.errorFor(AuthField.email),
              enabled: !form.isBusy,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: () => _vm.clearFieldError(AuthField.email),
            ),
            const SizedBox(height: 14),
            _AuthTextField(
              fieldKey: const Key('register-display-name'),
              controller: _displayName,
              label: text.auth_displayNameLabel,
              error: form.errorFor(AuthField.displayName),
              enabled: !form.isBusy,
              autofillHints: const [AutofillHints.nickname],
              onChanged: () => _vm.clearFieldError(AuthField.displayName),
            ),
            const SizedBox(height: 14),
            _AuthTextField(
              fieldKey: const Key('register-password'),
              controller: _password,
              label: text.auth_passwordLabel,
              error: form.errorFor(AuthField.password),
              enabled: !form.isBusy,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: () => _vm.clearFieldError(AuthField.password),
            ),
            const SizedBox(height: 14),
            _AuthTextField(
              fieldKey: const Key('register-confirm-password'),
              controller: _confirmPassword,
              label: text.auth_confirmPasswordLabel,
              error: form.errorFor(AuthField.confirmPassword),
              enabled: !form.isBusy,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
              onChanged: () => _vm.clearFieldError(AuthField.confirmPassword),
            ),
            const SizedBox(height: 18),
            if (formError != null) ...[
              _AuthBanner(
                key: const Key('register-form-error'),
                color: _banner,
                icon: Icons.error_outline,
                iconColor: _alert,
                message: text.authFormError(formError),
              ),
              const SizedBox(height: 18),
            ],
            _AuthSubmitButton(
              buttonKey: const Key('register-submit'),
              label: text.auth_registerAction,
              busy: form.isBusy,
              onPressed: _submit,
            ),
          ],
        ),
      );
    },
  );
}

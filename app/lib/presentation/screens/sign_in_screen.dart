import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../auth/account_view_model.dart';
import '../auth/auth_ui_models.dart';
import '../auth/register_view_model.dart';
import '../auth/sign_in_view_model.dart';

part 'account_screen.dart';
part 'register_screen.dart';

const _paper = Color(0xfff7f4e9);
const _ink = Color(0xff1e2928);
const _mint = Color(0xffd7eaff);
const _field = Color(0xff5145cd);
const _banner = Color(0xffffe6e6);
const _alert = Color(0xffb3261e);

/// One localized text per field error, form error and notice (FR-014, D4).
extension AuthMessages on AppLocalizations {
  String authFieldError(AuthFieldError error) => switch (error) {
    AuthFieldError.invalidEmail => auth_errorInvalidEmail,
    AuthFieldError.passwordRequired => auth_errorPasswordRequired,
    AuthFieldError.passwordTooShort => auth_errorPasswordTooShort,
    AuthFieldError.passwordTooLong => auth_errorPasswordTooLong,
    AuthFieldError.passwordsDoNotMatch => auth_errorPasswordsDoNotMatch,
    AuthFieldError.displayNameRequired => auth_errorDisplayNameRequired,
    AuthFieldError.displayNameTooLong => auth_errorDisplayNameTooLong,
    AuthFieldError.emailAlreadyRegistered => auth_errorEmailAlreadyRegistered,
  };

  String authFormError(AuthFormError error) => switch (error) {
    AuthFormError.wrongCredentials => auth_errorWrongCredentials,
    AuthFormError.checkDetails => auth_errorCheckDetails,
    AuthFormError.noConnection => auth_errorNoConnection,
    AuthFormError.notSupported => auth_errorNotSupported,
    AuthFormError.unexpected => auth_errorUnexpected,
  };

  String authNotice(AuthNotice notice) => switch (notice) {
    AuthNotice.accountCreated => auth_noticeAccountCreated,
    AuthNotice.sessionExpired => auth_noticeSessionExpired,
  };
}

/// Sign-in screen of UC-003 (FR-015), the only auth route the app wires.
/// It opens [RegisterScreen] itself and calls [onSignedIn] once the session
/// is stored and the post-sign-in sync has run. [notice] explains why it
/// was opened, for example [AuthNotice.sessionExpired] after a `401`.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    super.key,
    required this.createViewModel,
    required this.createRegisterViewModel,
    required this.onSignedIn,
    this.notice,
  });

  final SignInViewModel Function() createViewModel;
  final RegisterViewModel Function() createRegisterViewModel;
  final VoidCallback onSignedIn;
  final AuthNotice? notice;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late final SignInViewModel _vm;
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  AuthNotice? _notice;

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
    _notice = widget.notice;
  }

  @override
  void dispose() {
    _vm.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await _vm.submit(email: _email.text, password: _password.text);
    if (!mounted || !_vm.isSignedIn) return;
    widget.onSignedIn();
  }

  Future<void> _openRegister() async {
    final email = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) =>
            RegisterScreen(createViewModel: widget.createRegisterViewModel),
      ),
    );
    if (!mounted || email == null) return;
    _vm.clearErrors();
    setState(() {
      _email.text = email;
      _password.clear();
      _notice = AuthNotice.accountCreated;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final text = context.l10n;
      final form = _vm.state;
      final notice = _notice;
      final formError = form.formError;
      return Scaffold(
        appBar: AppBar(),
        body: _AuthPage(
          children: [
            _AuthTitle(text.auth_signInTitle),
            const SizedBox(height: 6),
            Text(
              text.auth_signInSubtitle,
              style: const TextStyle(fontSize: 18, height: 1.4),
            ),
            const SizedBox(height: 22),
            if (notice != null) ...[
              _AuthBanner(
                key: const Key('sign-in-notice'),
                color: _mint,
                icon: Icons.check_circle_outline,
                message: text.authNotice(notice),
              ),
              const SizedBox(height: 18),
            ],
            _AuthTextField(
              fieldKey: const Key('sign-in-email'),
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
              fieldKey: const Key('sign-in-password'),
              controller: _password,
              label: text.auth_passwordLabel,
              error: form.errorFor(AuthField.password),
              enabled: !form.isBusy,
              obscure: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
              onChanged: () => _vm.clearFieldError(AuthField.password),
            ),
            const SizedBox(height: 18),
            if (formError != null) ...[
              _AuthBanner(
                key: const Key('sign-in-form-error'),
                color: _banner,
                icon: Icons.error_outline,
                iconColor: _alert,
                message: text.authFormError(formError),
              ),
              const SizedBox(height: 18),
            ],
            _AuthSubmitButton(
              buttonKey: const Key('sign-in-submit'),
              label: text.auth_loginAction,
              busy: form.isBusy,
              onPressed: _submit,
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xffcccfc3)),
            Row(
              children: [
                Expanded(child: Text(text.auth_noAccountPrompt)),
                TextButton(
                  key: const Key('sign-in-open-register'),
                  onPressed: form.isBusy ? null : _openRegister,
                  child: Text(text.auth_registerAction),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _AuthPage extends StatelessWidget {
  const _AuthPage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class _AuthTitle extends StatelessWidget {
  const _AuthTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.8,
    ),
  );
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.error,
    required this.enabled,
    required this.onChanged,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final AuthFieldError? error;
  final bool enabled;
  final VoidCallback onChanged;
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final message = error;
    return TextField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      obscureText: obscure,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      onChanged: (_) => onChanged(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        labelText: label,
        errorText: message == null
            ? null
            : context.l10n.authFieldError(message),
        errorMaxLines: 3,
        prefixIcon: Icon(
          obscure
              ? Icons.lock_outline_rounded
              : keyboardType == TextInputType.emailAddress
              ? Icons.alternate_email_rounded
              : Icons.person_outline_rounded,
        ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
      ),
    );
  }
}

class _AuthBanner extends StatelessWidget {
  const _AuthBanner({
    super.key,
    required this.color,
    required this.icon,
    required this.message,
    this.iconColor = _ink,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;
  final String message;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(26),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 16, color: _ink, height: 1.35),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AuthSubmitButton extends StatelessWidget {
  const _AuthSubmitButton({
    required this.buttonKey,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final Key buttonKey;
  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    key: buttonKey,
    style: FilledButton.styleFrom(
      backgroundColor: _field,
      foregroundColor: _paper,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    onPressed: busy ? null : onPressed,
    child: busy
        ? const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: _paper),
          )
        : Text(
            label,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
  );
}

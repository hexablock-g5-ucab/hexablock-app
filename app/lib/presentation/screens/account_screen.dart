part of 'sign_in_screen.dart';

/// Profile route of Home (UC-003 A4, A11): the account view with sign out
/// when a session is stored, otherwise [SignInScreen]. It shows no player
/// name, because the session holds only the token. [onSignedOut] is called
/// once the session is cleared, so the caller can return to Home.
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.createViewModel,
    required this.createSignInViewModel,
    required this.createRegisterViewModel,
    required this.onSignedIn,
    required this.onSignedOut,
  });

  final AccountViewModel Function() createViewModel;
  final SignInViewModel Function() createSignInViewModel;
  final RegisterViewModel Function() createRegisterViewModel;
  final VoidCallback onSignedIn;
  final VoidCallback onSignedOut;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AccountViewModel _vm;

  /// Signed out from this view: keep it on screen while the caller leaves,
  /// instead of flashing the sign-in form.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
    _vm.load();
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    await _vm.signOut();
    if (!mounted || _vm.state.status != AccountStatus.signedOut) return;
    setState(() => _leaving = true);
    widget.onSignedOut();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final account = _vm.state;
      return switch (account.status) {
        AccountStatus.checking => const Scaffold(
          appBar: _AccountAppBar(),
          body: Center(child: CircularProgressIndicator(color: _field)),
        ),
        AccountStatus.signedOut when !_leaving => SignInScreen(
          createViewModel: widget.createSignInViewModel,
          createRegisterViewModel: widget.createRegisterViewModel,
          onSignedIn: widget.onSignedIn,
        ),
        _ => _accountView(context, account),
      };
    },
  );

  Widget _accountView(BuildContext context, AccountState account) {
    final text = context.l10n;
    return Scaffold(
      appBar: const _AccountAppBar(),
      body: _AuthPage(
        children: [
          _AuthTitle(text.auth_signInTitle),
          const SizedBox(height: 6),
          Text(
            text.auth_signInSubtitle,
            style: const TextStyle(fontSize: 18, height: 1.4),
          ),
          const SizedBox(height: 22),
          _AuthBanner(
            key: const Key('account-status'),
            color: _mint,
            icon: Icons.verified_user_outlined,
            message: text.auth_signedInStatus,
          ),
          const SizedBox(height: 18),
          if (account.signOutFailed) ...[
            _AuthBanner(
              key: const Key('account-sign-out-error'),
              color: _banner,
              icon: Icons.error_outline,
              iconColor: _alert,
              message: text.auth_errorSignOutFailed,
            ),
            const SizedBox(height: 18),
          ],
          _AuthSubmitButton(
            buttonKey: const Key('account-sign-out'),
            label: text.auth_signOutAction,
            busy: account.isBusy,
            onPressed: _signOut,
          ),
        ],
      ),
    );
  }
}

class _AccountAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AccountAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) =>
      AppBar(backgroundColor: _paper, foregroundColor: _ink);
}

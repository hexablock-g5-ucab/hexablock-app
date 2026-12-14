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
    this.settingsBuilder,
  });

  final AccountViewModel Function() createViewModel;
  final SignInViewModel Function() createSignInViewModel;
  final RegisterViewModel Function() createRegisterViewModel;
  final VoidCallback onSignedIn;
  final VoidCallback onSignedOut;
  final WidgetBuilder? settingsBuilder;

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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff6a4fdc), Color(0xff28205e)],
              ),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0x30ffffff),
                  radius: 34,
                  child: Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  text.auth_signInTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 20,
                      color: Color(0xff7affd2),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        text.auth_signedInStatus,
                        key: const Key('account-status'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            text.auth_signInSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          if (widget.settingsBuilder case final builder?) ...[
            ListTile(
              key: const Key('account-settings'),
              leading: const Icon(Icons.tune_rounded),
              title: Text(text.common_settingsTitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              onTap: account.isBusy
                  ? null
                  : () => Navigator.of(context)
                        .push<void>(MaterialPageRoute<void>(builder: builder)),
            ),
            const SizedBox(height: 12),
          ],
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
          Center(
            child: TextButton.icon(
              key: const Key('account-sign-out'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              icon: account.isBusy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded),
              label: Text(text.auth_signOutAction),
              onPressed: account.isBusy ? null : _signOut,
            ),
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
  Widget build(BuildContext context) => AppBar();
}

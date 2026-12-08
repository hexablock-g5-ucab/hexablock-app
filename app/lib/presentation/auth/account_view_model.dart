import 'package:hexa_application/hexa_application.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_ui_models.dart';

/// State of the profile route opened from Home (UC-003 A4, A11). It reads
/// and clears the session only through [HasSessionUseCase] and
/// [SignOutUseCase], and never sees the token.
class AccountViewModel extends ChangeNotifier {
  AccountViewModel({required this._hasSession, required this._signOut});

  final UseCase<Unit, bool> _hasSession;
  final UseCase<Unit, Unit> _signOut;

  AccountState _state = const AccountState();
  bool _disposed = false;

  AccountState get state => _state;

  /// Reads whether a session is stored (A4). A session the device cannot
  /// read (A10) shows the sign-in form, so the player can sign in again.
  Future<void> load() async {
    final result = await _hasSession.execute(Unit.value);
    _emit(
      AccountState(
        status: switch (result) {
          Success(value: true) => AccountStatus.signedIn,
          Success(value: false) || Failure() => AccountStatus.signedOut,
        },
      ),
    );
  }

  /// Clears the session (A11). If the device storage fails (A10), the player
  /// stays signed in and sees an error. While it is pending the state is
  /// busy, and the screen disables the button.
  Future<void> signOut() async {
    _emit(AccountState(status: _state.status, isBusy: true));
    final result = await _signOut.execute(Unit.value);
    _emit(switch (result) {
      Success() => const AccountState(status: AccountStatus.signedOut),
      Failure() => AccountState(status: _state.status, signOutFailed: true),
    });
  }

  void _emit(AccountState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

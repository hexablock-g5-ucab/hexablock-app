import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

import '../presentation/auth/account_view_model.dart';
import '../presentation/auth/register_view_model.dart';
import '../presentation/auth/sign_in_view_model.dart';
import 'app_providers.dart';
import 'network_composition.dart';
import 'persistence_composition.dart';

/// Builds the sign-in and registration view models of UC-003 (FR-015) for
/// the composition root, next to `AppProviders` (D1).
///
/// Create it once per app with the same [PersistenceComposition] the match
/// saves use: progress sync and match saves must share one progress store,
/// so `serializeGameOperation` orders them. Every use case is wrapped in the
/// `LoggingUseCase` aspect, which logs operation names only, never the
/// request (BR-003-6).
final class AuthComposition {
  AuthComposition({
    required IAuthGateway auth,
    required ISessionStore session,
    required IProgressRepository progress,
    required IProgressGateway progressGateway,
    required List<GameId> games,
    ILogger logger = const DebugLogger(),
  }) : _login = AppProviders.decorate(
         'LoginUseCase',
         LoginUseCase(auth: auth, session: session),
         logger,
       ),
       _register = AppProviders.decorate(
         'RegisterUseCase',
         RegisterUseCase(auth: auth),
         logger,
       ),
       _sync = AppProviders.decorate(
         'SyncProgressUseCase',
         SyncProgressUseCase(repo: progress, gateway: progressGateway),
         logger,
       ),
       _hasSession = AppProviders.decorate(
         'HasSessionUseCase',
         HasSessionUseCase(session: session),
         logger,
       ),
       _signOut = AppProviders.decorate(
         'SignOutUseCase',
         SignOutUseCase(session: session),
         logger,
       ),
       _games = List<GameId>.unmodifiable(games);

  /// [games] are the variants whose progress is synced after a sign-in,
  /// for example the ids of `AppProviders.catalog`.
  factory AuthComposition.from(
    NetworkComposition network,
    PersistenceComposition persistence, {
    required List<GameId> games,
    ILogger logger = const DebugLogger(),
  }) => AuthComposition(
    auth: network.auth,
    session: network.sessionStore,
    progress: persistence.progress,
    progressGateway: network.progress,
    games: games,
    logger: logger,
  );

  final UseCase<LoginRequest, Session> _login;
  final UseCase<RegisterRequest, Unit> _register;
  final UseCase<GameId, Progress> _sync;
  final UseCase<Unit, bool> _hasSession;
  final UseCase<Unit, Unit> _signOut;
  final List<GameId> _games;

  SignInViewModel createSignInViewModel() =>
      SignInViewModel(login: _login, syncProgress: _sync, games: _games);

  RegisterViewModel createRegisterViewModel() =>
      RegisterViewModel(register: _register);

  /// The profile route's view model: the account view or the sign-in form
  /// (UC-003 A4), and sign out (A11).
  AccountViewModel createAccountViewModel() =>
      AccountViewModel(hasSession: _hasSession, signOut: _signOut);
}

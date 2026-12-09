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
/// saves use: progress sync, sign out and match saves must share one
/// progress store and one score queue, so `serializeGameOperation` orders
/// them. Every use case is wrapped in the `LoggingUseCase` aspect, which
/// logs operation names only, never the request (BR-003-6).
final class AuthComposition {
  factory AuthComposition({
    required IAuthGateway auth,
    required ISessionStore session,
    required IProgressRepository progress,
    required IProgressGateway progressGateway,
    required IScoreQueue scores,
    required ILeaderboardGateway leaderboard,
    required List<GameId> games,
    ILogger logger = const DebugLogger(),
  }) {
    final sync = AppProviders.decorate(
      'SyncProgressUseCase',
      SyncProgressUseCase(repo: progress, gateway: progressGateway),
      logger,
    );
    return AuthComposition._(
      auth: auth,
      session: session,
      sync: sync,
      signOut: AppProviders.decorate(
        'SignOutUseCase',
        SignOutUseCase(
          session: session,
          progress: progress,
          scores: scores,
          syncProgress: sync,
          syncScores: AppProviders.decorate(
            'SyncLeaderboardUseCase',
            SyncLeaderboardUseCase(queue: scores, gateway: leaderboard),
            logger,
          ),
          games: games,
        ),
        logger,
      ),
      games: games,
      logger: logger,
    );
  }

  AuthComposition._({
    required IAuthGateway auth,
    required ISessionStore session,
    required this._sync,
    required this._signOut,
    required List<GameId> games,
    required ILogger logger,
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
       _hasSession = AppProviders.decorate(
         'HasSessionUseCase',
         HasSessionUseCase(session: session),
         logger,
       ),
       _games = List<GameId>.unmodifiable(games);

  /// [games] are the variants whose progress is synced after a sign-in and
  /// synced then cleared on sign out (BR-003-13): all the ids of
  /// `AppProviders.catalog`.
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
    scores: persistence.scores,
    leaderboard: network.leaderboard,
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

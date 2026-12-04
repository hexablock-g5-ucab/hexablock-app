import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../presentation/leaderboard/leaderboard_ui_models.dart';
import '../presentation/leaderboard/leaderboard_view_model.dart';
import '../presentation/screens/leaderboard_screen.dart';
import 'app_providers.dart';

/// Builds the leaderboard screen of UC-005 flow 5 (FR-017) for the
/// composition root, next to `AppProviders` (D1).
///
/// It builds its own `GetLeaderboardUseCase` around [gateway], wrapped in
/// the `LoggingUseCase` aspect. The use case is stateless, so it needs no
/// sharing with other compositions. [games] are the tabs, in order; the
/// level ids of a game played in levels come from whoever builds this
/// composition. Pass [buildScreen] as `AppProviders.leaderboardScreenBuilder`.
final class LeaderboardComposition {
  LeaderboardComposition({
    required ILeaderboardGateway gateway,
    required List<LeaderboardGame> games,
    ILogger logger = const DebugLogger(),
  }) : _getLeaderboard = AppProviders.decorate(
         'GetLeaderboardUseCase',
         GetLeaderboardUseCase(gateway: gateway),
         logger,
       ),
       _games = List<LeaderboardGame>.unmodifiable(games);

  final UseCase<LeaderboardQuery, Leaderboard> _getLeaderboard;
  final List<LeaderboardGame> _games;

  LeaderboardViewModel createViewModel() =>
      LeaderboardViewModel(getLeaderboard: _getLeaderboard, games: _games);

  /// A `WidgetBuilder` for the leaderboard route.
  Widget buildScreen(BuildContext context) =>
      LeaderboardScreen(createViewModel: createViewModel);
}

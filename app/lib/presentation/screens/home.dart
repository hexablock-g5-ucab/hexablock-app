part of '../../main.dart';

class _Home extends StatefulWidget {
  const _Home({required this.providers});

  final AppProviders providers;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  static const GameId _sortId = GameId('hexa-sort');
  static const GameId _mergeId = GameId('hexa-merge');

  Map<GameId, Score> _bestScores = const <GameId, Score>{};
  Map<GameId, int> _completedCounts = const <GameId, int>{};

  @override
  void initState() {
    super.initState();
    _refreshProgressSummaries();
  }

  @override
  void didUpdateWidget(covariant _Home oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.providers != widget.providers) {
      _refreshProgressSummaries();
    }
  }

  Future<void> _refreshProgressSummaries() async {
    final providers = widget.providers;
    final modules = providers.catalog.all();
    final nextBest = <GameId, Score>{};
    final nextCompleted = <GameId, int>{};
    for (final module in modules) {
      // Each module's declared progressKind says which record Home shows, so
      // a new variant needs no change here (UC-004 Flow C). Any other model
      // or a failure shows the defaults.
      final loaded = await providers.loadProgressUseCase.execute(module.id);
      switch (module.progressKind) {
        case ProgressKind.highScore:
          nextBest[module.id] = switch (loaded) {
            Success(value: HighScoreProgress(:final best)) => best,
            _ => const Score(),
          };
        case ProgressKind.levels:
          nextCompleted[module.id] = switch (loaded) {
            Success(value: LevelProgress(:final completed)) => completed.length,
            _ => 0,
          };
      }
    }
    if (!mounted || !identical(providers, widget.providers)) return;
    setState(() {
      _bestScores = Map<GameId, Score>.unmodifiable(nextBest);
      _completedCounts = Map<GameId, int>.unmodifiable(nextCompleted);
    });
  }

  bool _canOpenVariant(GameModule module) {
    final providers = widget.providers;
    if (module.progressKind == ProgressKind.levels) {
      return providers.levelSelectScreenBuilder != null &&
          providers.uiModules.containsKey(module.id);
    }
    return providers.canBuildGameScreen(module.id);
  }

  Future<void> _openVariant(GameModule module) async {
    if (module.id == HexaLinesFactory.gameId) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => _Lines(providers: widget.providers),
        ),
      );
      await _refreshProgressSummaries();
      return;
    }

    if (module.progressKind == ProgressKind.levels) {
      final levelBuilder = widget.providers.levelSelectScreenBuilder;
      if (levelBuilder == null) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (ctx) => levelBuilder(ctx, widget.providers, module.id),
        ),
      );
      await _refreshProgressSummaries();
      return;
    }

    final screen = widget.providers.buildGameScreen(module.id);
    if (screen == null) return;
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => screen));
    await _refreshProgressSummaries();
  }

  Future<void> _openRouteSlot(WidgetBuilder? builder) async {
    if (builder == null) return;
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: builder));
    await _refreshProgressSummaries();
  }

  Key _openKeyFor(GameId id) => id == HexaLinesFactory.gameId
      ? const Key('open-lines')
      : Key('open-${id.value}');

  Key _summaryKeyFor(GameId id) => id == HexaLinesFactory.gameId
      ? const Key('lines-best-score')
      : Key('progress-summary-${id.value}');

  String _titleFor(BuildContext context, GameModule module) {
    final uiModule = widget.providers.uiModules[module.id];
    if (uiModule != null) return uiModule.title(context);
    if (module.id == _sortId) return context.l10n.sort_title;
    if (module.id == _mergeId) return context.l10n.merge_title;
    return module.name;
  }

  String _summaryTextFor(BuildContext context, GameModule module) =>
      switch (module.progressKind) {
        ProgressKind.highScore => context.l10n.common_bestScore(
          (_bestScores[module.id] ?? const Score()).value,
        ),
        ProgressKind.levels => context.l10n.common_levelsProgress(
          _completedCounts[module.id] ?? 0,
        ),
      };

  IconData _iconFor(GameId id) {
    if (id == _sortId) return Icons.layers_outlined;
    if (id == _mergeId) return Icons.filter_2_outlined;
    return Icons.hexagon_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final catalogModules = widget.providers.catalog.all();
    final registeredIds = catalogModules.map((m) => m.id).toSet();
    final comingSoonPlaceholders = <(String, String, IconData)>[
      if (!registeredIds.contains(_sortId))
        ('sort-option', text.sort_title, Icons.layers_outlined),
      if (!registeredIds.contains(_mergeId))
        ('merge-option', text.merge_title, Icons.filter_2_outlined),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        elevation: 0,
        actions: [
          if (widget.providers.leaderboardScreenBuilder != null)
            IconButton(
              key: const Key('home-leaderboard'),
              tooltip: text.common_leaderboardTitle,
              onPressed: () =>
                  _openRouteSlot(widget.providers.leaderboardScreenBuilder),
              icon: const Icon(Icons.leaderboard_outlined),
            ),
          if (widget.providers.authScreenBuilder != null)
            IconButton(
              key: const Key('home-auth'),
              tooltip: text.auth_loginAction,
              onPressed: () =>
                  _openRouteSlot(widget.providers.authScreenBuilder),
              icon: const Icon(Icons.person_outline),
            ),
          if (widget.providers.settingsScreenBuilder != null)
            IconButton(
              key: const Key('home-settings'),
              tooltip: text.common_settingsTitle,
              onPressed: () =>
                  _openRouteSlot(widget.providers.settingsScreenBuilder),
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
      body: _PageBody(
        children: [
          Text(
            text.common_appTitle,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 46,
              letterSpacing: -2.8,
              color: _ink,
            ),
          ),
          const Divider(color: _ink),
          const SizedBox(height: 18),
          Text(
            text.common_chooseGame,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          for (final module in catalogModules) ...[
            if (module.id == HexaLinesFactory.gameId)
              Material(
                color: _field,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: _openKeyFor(module.id),
                  onTap: () => _openVariant(module),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _BoardPrint(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 8, 18, 18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _titleFor(context, module),
                                    style: const TextStyle(
                                      fontSize: 32,
                                      color: _paper,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _summaryTextFor(context, module),
                                    key: _summaryKeyFor(module.id),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: _mint,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward, color: _mint),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Material(
                color: _field,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: _openKeyFor(module.id),
                  onTap: _canOpenVariant(module)
                      ? () => _openVariant(module)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Icon(_iconFor(module.id), color: _mint, size: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _titleFor(context, module),
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: _paper,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _summaryTextFor(context, module),
                                key: _summaryKeyFor(module.id),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _mint,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward, color: _mint),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
          for (final (key, title, icon) in comingSoonPlaceholders)
            ListTile(
              key: Key(key),
              contentPadding: EdgeInsets.zero,
              enabled: false,
              leading: Icon(icon),
              title: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              trailing: Text(
                text.common_comingSoon,
                style: const TextStyle(color: Color(0xff586461)),
              ),
              shape: const Border(bottom: BorderSide(color: Color(0xffcccfc3))),
            ),
        ],
      ),
    );
  }
}

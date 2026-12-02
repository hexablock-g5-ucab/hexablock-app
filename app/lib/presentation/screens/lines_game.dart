part of '../../main.dart';

class _LinesGame extends StatefulWidget {
  const _LinesGame({required this.loadRecord, required this.saveRecord});

  final UseCase<GameId, Score> loadRecord;
  final UseCase<GameResult, Score> saveRecord;

  @override
  State<_LinesGame> createState() => _LinesGameState();
}

class _LinesGameState extends State<_LinesGame> {
  static const _gameId = GameId('hexa-lines');
  late GameEngine<TileColor, PlacePiece, LinesState> _engine;
  final _elapsed = Stopwatch();
  Score? _record;
  GameResult? _finishedGame;
  int _recordRequest = 0;
  bool _recordBusy = false;
  bool _recordFailed = false;
  int? _slot;
  int _rotation = 0;
  String Function(AppLocalizations)? _feedback;

  @override
  void initState() {
    super.initState();
    _engine = _createEngine();
    _elapsed.start();
    _refreshRecord();
  }

  void _refreshRecord() {
    final game = _finishedGame;
    final request = game == null
        ? widget.loadRecord.execute(_gameId)
        : widget.saveRecord.execute(game);
    unawaited(_updateRecord(request));
  }

  Future<void> _updateRecord(Future<Result<Score, AppFailure>> update) async {
    final request = ++_recordRequest;
    setState(() {
      _recordBusy = true;
      _recordFailed = false;
    });
    final result = await update;
    // A defeat may start a save while the initial read is still pending.
    if (!mounted || request != _recordRequest) return;
    setState(() {
      _recordBusy = false;
      switch (result) {
        case Success(:final value):
          _record = value;
        case Failure():
          _recordFailed = true;
      }
    });
  }

  GameEngine<TileColor, PlacePiece, LinesState> _createEngine() {
    final source = SeededRandomPieceSource(linesCatalog);
    final random = SeededRandom(math.Random().nextInt(1 << 30));
    return GameEngine(
      rules: HexaLinesRules(source),
      scoring: const LinesScoring(),
      initialState: LinesState(
        board: HexBoard(HexagonShape(4)),
        random: random,
        tray: List.generate(3, (_) => source.next(random)),
      ),
    );
  }

  @override
  void dispose() {
    _elapsed.stop();
    _engine.close();
    super.dispose();
  }

  void _play(HexCoord anchor) {
    final slot = _slot;
    if (slot == null) {
      setState(() => _feedback = (text) => text.lines_choosePieceFirst);
      return;
    }

    final turn = _engine.play(
      PlacePiece(trayIndex: slot, anchor: anchor, rotation: _rotation),
    );
    setState(() {
      if (turn.events.any((event) => event is MoveRejected)) {
        _feedback = (text) => text.lines_invalidPlacement;
        return;
      }
      final cleared = turn.events.whereType<LinesCleared>().firstOrNull;
      _feedback = cleared == null
          ? null
          : (text) => text.lines_cleared(cleared.count);
      _slot = null;
      _rotation = 0;
    });
    final ended = turn.events.whereType<GameEnded>().firstOrNull;
    if (ended != null) {
      _elapsed.stop();
      _finishedGame = GameResult(
        gameId: _gameId,
        score: _engine.score,
        outcome: ended.outcome,
        moves: ended.turn,
        elapsed: _elapsed.elapsed,
      );
      _refreshRecord();
    }
  }

  void _restart() {
    final previous = _engine;
    setState(() {
      _engine = _createEngine();
      _slot = null;
      _rotation = 0;
      _feedback = null;
      _finishedGame = null;
    });
    _elapsed
      ..reset()
      ..start();
    previous.close();
    if (_recordFailed) _refreshRecord();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    final state = _engine.state;
    final ended = _engine.outcome == GameOutcome.defeat;
    final record = _record;
    return Scaffold(
      appBar: AppBar(title: Text(text.lines_title)),
      body: _PageBody(
        children: [
          Text(
            text.common_score(_engine.score.value),
            key: const Key('lines-score'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(text.lines_streak(state.streak)),
          if (record != null)
            Semantics(
              liveRegion: true,
              child: Text(text.common_bestScore(record.value)),
            ),
          const SizedBox(height: 12),
          ColoredBox(
            color: _field,
            child: AspectRatio(
              aspectRatio: 1,
              child: _HexGrid(
                cells: {
                  for (final coord in state.board.shape.cells)
                    coord: state.board[coord],
                },
                onTap: ended ? null : _play,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_recordFailed)
            Row(
              children: [
                Expanded(child: Text(text.lines_recordUnavailable)),
                TextButton(
                  onPressed: _refreshRecord,
                  child: Text(text.lines_retryRecord),
                ),
              ],
            ),
          if (ended) ...[
            Text(text.common_defeatTitle),
            FilledButton(
              onPressed: _recordBusy ? null : _restart,
              child: Text(text.common_retry),
            ),
          ] else ...[
            Row(
              children: [
                for (final (index, piece) in state.tray.indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Semantics(
                        key: piece == null
                            ? null
                            : ValueKey('lines-slot-$index'),
                        label: text.lines_trayPiece(index + 1),
                        selected: _slot == index,
                        child: InkWell(
                          onTap: piece == null
                              ? null
                              : () => setState(() {
                                  _slot = index;
                                  _rotation = 0;
                                  _feedback = null;
                                }),
                          child: ColoredBox(
                            color: _slot == index
                                ? _mint
                                : const Color(0xffdddacf),
                            child: SizedBox(
                              height: 68,
                              child: piece == null
                                  ? null
                                  : _HexGrid(
                                      cells: piece
                                          .rotated(
                                            _slot == index ? _rotation : 0,
                                          )
                                          .placedAt(const HexCoord(0, 0)),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            OutlinedButton(
              onPressed: _slot == null
                  ? null
                  : () => setState(() {
                      _rotation = (_rotation + 1) % 6;
                      _feedback = null;
                    }),
              child: Text(text.lines_rotate),
            ),
            Semantics(
              liveRegion: true,
              child: Text(_feedback?.call(text) ?? text.lines_placeHint),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lays out the same axial grid for the board and its tray previews.
class _HexGrid extends StatelessWidget {
  const _HexGrid({required this.cells, this.onTap});
  final Map<HexCoord, TileColor?> cells;
  final void Function(HexCoord)? onTap;

  @override
  Widget build(BuildContext context) {
    const root3 = 1.7320508075688772;
    final points = {
      for (final c in cells.keys) c: Offset(root3 * (c.q + c.r / 2), 1.5 * c.r),
    };
    final xs = points.values.map((p) => p.dx);
    final ys = points.values.map((p) => p.dy);
    final left = xs.reduce(math.min);
    final top = ys.reduce(math.min);
    final span = Offset(xs.reduce(math.max) - left, ys.reduce(math.max) - top);
    return LayoutBuilder(
      builder: (context, bounds) {
        final radius = math.min(
          bounds.maxWidth / (span.dx + root3 + .5),
          bounds.maxHeight / (span.dy + 2.5),
        );
        final origin = Offset(
          (bounds.maxWidth - span.dx * radius) / 2,
          (bounds.maxHeight - span.dy * radius) / 2,
        );
        return Stack(
          children: [
            for (final entry in points.entries)
              Positioned(
                left:
                    origin.dx +
                    (entry.value.dx - left - root3 / 2) * radius +
                    1,
                top: origin.dy + (entry.value.dy - top - 1) * radius + 1,
                width: math.max(0, root3 * radius - 2),
                height: math.max(0, 2 * radius - 2),
                child: ClipPath(
                  clipper: const _HexTileClipper(),
                  child: Material(
                    color: switch (cells[entry.key]) {
                      TileColor.red => const Color(0xffea826f),
                      TileColor.blue => const Color(0xff8bd2ea),
                      TileColor.green => _mint,
                      TileColor.yellow => const Color(0xffffcf68),
                      TileColor.purple => const Color(0xffcbb4ec),
                      null => const Color(0xff336360),
                    },
                    child: onTap == null
                        ? null
                        : InkWell(
                            key: ValueKey(
                              'lines-cell-${entry.key.q}-${entry.key.r}',
                            ),
                            onTap: () => onTap!(entry.key),
                            child: Semantics(
                              label: context.l10n.lines_cell(
                                entry.key.q,
                                entry.key.r,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HexTileClipper extends CustomClipper<Path> {
  const _HexTileClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height / 4)
    ..lineTo(size.width, size.height * 3 / 4)
    ..lineTo(size.width / 2, size.height)
    ..lineTo(0, size.height * 3 / 4)
    ..lineTo(0, size.height / 4)
    ..close();

  @override
  bool shouldReclip(_HexTileClipper oldClipper) => false;
}

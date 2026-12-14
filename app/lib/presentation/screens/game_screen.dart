import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../game/game_view_model.dart';
import '../prism.dart';
import '../game/game_ui_module.dart';

/// Shared gameplay screen delegating title, header, board rendering and
/// controls to [IGameUiModule] and user actions to [GameViewModel]. Remains
/// completely variant-agnostic (OCP).
class GameScreen<TMove> extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.uiModule,
    required this.createViewModel,
    this.setup,
    this.onNextLevel,
  });

  final IGameUiModule<TMove> uiModule;
  final GameViewModel<TMove> Function() createViewModel;
  final GameSetup? setup;
  final VoidCallback? onNextLevel;

  @override
  State<GameScreen<TMove>> createState() => _GameScreenState<TMove>();
}

class _GameScreenState<TMove> extends State<GameScreen<TMove>> {
  late final GameViewModel<TMove> _vm;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    _vm = widget.createViewModel();
    _vm.startNewGame(setup: widget.setup);
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _advanceAfterSaving(VoidCallback next) async {
    if (_advancing) return;
    _advancing = true;
    try {
      await _vm.retrySaveIfNeeded();
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (_vm.hasUnsavedTerminalResult) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.common_saveFailed)));
        return;
      }
      next();
    } finally {
      _advancing = false;
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final text = context.l10n;
      final ui = _vm.state;
      final isDefeat = ui.outcome == GameOutcome.defeat;
      final isVictory = ui.isVictory;
      final nextLevel = widget.onNextLevel;
      final header = widget.uiModule.buildHeader(context, _vm);
      final controls = (isDefeat || isVictory)
          ? null
          : widget.uiModule.buildControls(context, _vm);

      return PopScope(
        canPop: !_vm.hasUnsavedTerminalResult,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          await _vm.retrySaveIfNeeded();
          if (!context.mounted) return;
          if (_vm.hasUnsavedTerminalResult) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(text.common_saveFailed)));
          } else if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.uiModule.title(context)),
            actions: [
              if (ui.canUndo)
                IconButton(
                  key: const Key('game-undo'),
                  tooltip: text.common_undo,
                  onPressed: _vm.onUndo,
                  icon: const Icon(Icons.undo),
                ),
            ],
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 26),
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        ScorePanel(
                          score: ui.score.value,
                          child: Text(
                            text.common_score(ui.score.value),
                            key: widget.uiModule.scoreKey,
                            style: scoreStyle(context),
                          ),
                        ),
                        ?header,
                      ],
                    ),
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const RadialGradient(
                          center: Alignment(-.3, -.5),
                          radius: 1.15,
                          colors: [
                            Color(0xff37466d),
                            Color(0xff141c39),
                            Color(0xff090e22),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: const Color(0x557687be),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33071438),
                            blurRadius: 16,
                            offset: Offset(0, 7),
                          ),
                        ],
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: widget.uiModule.buildBoard(_vm),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (isDefeat)
                      _OutcomeBanner(
                        panelKey: const Key('defeat-panel'),
                        title: text.common_defeatTitle,
                        score: ui.score.value,
                        primaryKey: const Key('defeat-retry'),
                        primaryLabel: text.common_retry,
                        onPrimary: () async {
                          await _vm.startNewGame(setup: widget.setup);
                          if (context.mounted && _vm.hasUnsavedTerminalResult) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(text.common_saveFailed)),
                            );
                          }
                        },
                      )
                    else if (isVictory)
                      _OutcomeBanner(
                        panelKey: const Key('victory-panel'),
                        title: text.common_victoryTitle,
                        score: ui.score.value,
                        primaryKey: const Key('victory-primary'),
                        primaryLabel: ui.canContinueAfterVictory
                            ? text.common_continue
                            : (nextLevel != null
                                  ? text.common_nextLevel
                                  : text.common_retry),
                        onPrimary: ui.canContinueAfterVictory
                            ? _vm.onContinuePlaying
                            : nextLevel != null
                            ? () => _advanceAfterSaving(nextLevel)
                            : () => _vm.startNewGame(setup: widget.setup),
                      )
                    else
                      ?controls,
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _OutcomeBanner extends StatelessWidget {
  const _OutcomeBanner({
    required this.panelKey,
    required this.title,
    required this.score,
    required this.primaryKey,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final Key panelKey;
  final String title;
  final int score;
  final Key primaryKey;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n;
    return Card(
      key: panelKey,
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (panelKey == const Key('victory-panel'))
              const AwardStar(size: 52),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(text.common_score(score)),
            const SizedBox(height: 16),
            FilledButton(
              key: primaryKey,
              onPressed: onPrimary,
              child: Text(primaryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

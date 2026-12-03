import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/presentation/game/game_view_model.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';

import '../mothers/view_model_mother.dart';

final class GameViewModelTestApi {
  late final GameViewModel<PlacePiece> _vm;
  late final LinesMoveInput _linesInput;
  bool _sawConsumableVictory = false;

  Future<GameViewModelTestApi> givenStartedLinesMatch() async {
    final module = ViewModelMother.singleCellLinesModule();
    final providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: ViewModelMother.silentLogger(),
      extraModules: [module],
    );
    _vm = providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  Future<GameViewModelTestApi> givenStartedUndoableMatch() async {
    final module = ViewModelMother.undoableModule();
    final providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: ViewModelMother.silentLogger(),
      extraModules: [module],
    );
    _vm = providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  Future<GameViewModelTestApi> givenStartedMilestoneMatch() async {
    final module = ViewModelMother.milestoneModule();
    final providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: ViewModelMother.silentLogger(),
      extraModules: [module],
    );
    _vm = providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  GameViewModelTestApi givenSlotSelectedAndRotatedTwice(int slot) {
    _linesInput
      ..selectSlot(slot)
      ..rotateClockwise()
      ..rotateClockwise();
    _vm.notifyControlsChanged();
    return this;
  }

  Future<GameViewModelTestApi> whenTappingCenterCell() async {
    await _vm.onGesture(ViewModelMother.centerTap());
    return this;
  }

  Future<GameViewModelTestApi> whenPressingUndo() async {
    await _vm.onUndo();
    return this;
  }

  Future<GameViewModelTestApi> whenTriggeringMilestoneAndContinuing() async {
    _linesInput.selectSlot(0);
    await _vm.onGesture(ViewModelMother.centerTap());
    _sawConsumableVictory =
        _vm.state.isVictory && _vm.state.canContinueAfterVictory;
    _vm.onContinuePlaying();
    return this;
  }

  GameViewModelTestApi thenSelectionWasReset() {
    expect(_linesInput.selectedTrayIndex, isNull);
    expect(_linesInput.rotation, 0);
    return this;
  }

  GameViewModelTestApi thenScoreIncreased() {
    expect(_vm.state.score.value, greaterThan(0));
    return this;
  }

  GameViewModelTestApi thenScoreIsZero() {
    expect(_vm.state.score.value, 0);
    return this;
  }

  GameViewModelTestApi thenCanUndoIsFalse() {
    expect(_vm.state.canUndo, isFalse);
    return this;
  }

  GameViewModelTestApi thenVictoryClearedAndMatchContinues() {
    expect(_sawConsumableVictory, isTrue);
    expect(_vm.state.isVictory, isFalse);
    expect(_vm.state.outcome, GameOutcome.ongoing);
    return this;
  }
}

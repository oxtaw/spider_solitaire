import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_state.dart';
import '../logic/game_rules.dart';

class GameNotifier extends StateNotifier<GameState> {
  Timer? _timer;

  GameNotifier() : super(GameState()) {
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status == GameStatus.playing) {
        state = GameState(
          columns: state.columns,
          stock: state.stock,
          completedSuits: state.completedSuits,
          score: state.score,
          elapsedSeconds: state.elapsedSeconds + 1,
          difficulty: state.difficulty,
          status: state.status,
          history: state.history,
          emptyStockDeals: state.emptyStockDeals,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void newGame(Difficulty difficulty) {
    state = state.newGame(difficulty);
    _startTimer();
  }

  bool moveCards(int sourceCol, int cardIndex, int targetCol) {
    if (!GameRules.canMoveCard(state, sourceCol, cardIndex, targetCol)) {
      return false;
    }
    state = GameRules.moveCards(state, sourceCol, cardIndex, targetCol);
    return true;
  }

  void dealCards() {
    state = GameRules.dealCards(state);
  }

  void undo() {
    state = GameRules.undo(state);
  }

  String get timeDisplay {
    final m = (state.elapsedSeconds / 60).floor();
    final s = state.elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});

import '../models/card.dart';
import '../models/column.dart';
import '../models/game_state.dart';

class GameRules {
  static bool canMoveCard(GameState state, int sourceCol, int cardIndex, int targetCol) {
    if (sourceCol == targetCol) return false;
    if (sourceCol < 0 || sourceCol >= 10) return false;
    if (targetCol < 0 || targetCol >= 10) return false;
    if (cardIndex < 0 || cardIndex >= state.columns[sourceCol].length) return false;

    final sourceColState = state.columns[sourceCol];
    final targetColState = state.columns[targetCol];

    if (!sourceColState.cards[cardIndex].faceUp) return false;

    final movable = sourceColState.cards.sublist(cardIndex);
    return targetColState.canAcceptMultiple(movable);
  }

  static List<GameCard> getMovableCards(GameState state, int column, int cardIndex) {
    if (column < 0 || column >= 10) return [];
    final col = state.columns[column];
    if (cardIndex < 0 || cardIndex >= col.length) return [];
    if (!col.cards[cardIndex].faceUp) return [];
    return col.cards.sublist(cardIndex);
  }

  static GameState moveCards(GameState state, int sourceCol, int cardIndex, int targetCol) {
    if (!canMoveCard(state, sourceCol, cardIndex, targetCol)) return state;

    final newColumns = state.columns.map((c) => c.copy()).toList();
    final cards = newColumns[sourceCol].removeCards(cardIndex);
    newColumns[targetCol].addCards(cards);

    final entry = HistoryEntry(
      sourceColumn: sourceCol,
      targetColumn: targetCol,
      cardCount: cards.length,
      wasFaceDown: newColumns[sourceCol].isNotEmpty &&
          newColumns[sourceCol].last!.faceUp &&
          cardIndex > 0,
    );

    int newScore = state.score - 1;

    final completedSuits = List<SuitType>.from(state.completedSuits);
    final removedCards = newColumns[targetCol].removeCompleteRun();
    if (removedCards.isNotEmpty) {
      completedSuits.add(removedCards.first.suit);
      newScore += 100;
    }

    final newStatus = completedSuits.length == 8 ? GameStatus.won : GameStatus.playing;

    return GameState(
      columns: newColumns,
      stock: List<GameCard>.from(state.stock),
      completedSuits: completedSuits,
      score: newScore,
      elapsedSeconds: state.elapsedSeconds,
      difficulty: state.difficulty,
      status: newStatus,
      history: [...state.history, entry],
      emptyStockDeals: state.emptyStockDeals,
    );
  }

  static GameState dealCards(GameState state) {
    if (!state.canDeal) return state;
    if (!state.isAllColumnsNotEmpty) return state;

    final newColumns = state.columns.map((c) => c.copy()).toList();
    final newStock = List<GameCard>.from(state.stock);

    for (int col = 0; col < 10; col++) {
      final card = newStock.removeAt(0);
      card.faceUp = true;
      newColumns[col].cards.add(card);
    }

    final entry = HistoryEntry(
      sourceColumn: -1,
      targetColumn: -1,
      cardCount: 10,
      isDeckDeal: true,
    );

    int newScore = state.score - 1;
    final completedSuits = List<SuitType>.from(state.completedSuits);

    for (int col = 0; col < 10; col++) {
      final removed = newColumns[col].removeCompleteRun();
      if (removed.isNotEmpty) {
        completedSuits.add(removed.first.suit);
        newScore += 100;
      }
    }

    final newStatus = completedSuits.length == 8 ? GameStatus.won : GameStatus.playing;

    return GameState(
      columns: newColumns,
      stock: newStock,
      completedSuits: completedSuits,
      score: newScore,
      elapsedSeconds: state.elapsedSeconds,
      difficulty: state.difficulty,
      status: newStatus,
      history: [...state.history, entry],
      emptyStockDeals: state.emptyStockDeals,
    );
  }

  static GameState undo(GameState state) {
    if (state.history.isEmpty) return state;

    final lastEntry = state.history.last;
    final newHistory = List<HistoryEntry>.from(state.history)..removeLast();

    if (lastEntry.isDeckDeal) {
      final newColumns = state.columns.map((c) => c.copy()).toList();
      final newStock = List<GameCard>.from(state.stock);

      for (int col = 9; col >= 0; col--) {
        final card = newColumns[col].cards.removeLast();
        card.faceUp = false;
        newStock.insert(0, card);
      }

      return GameState(
        columns: newColumns,
        stock: newStock,
        completedSuits: List<SuitType>.from(state.completedSuits),
        score: state.score - 1,
        elapsedSeconds: state.elapsedSeconds,
        difficulty: state.difficulty,
        status: GameStatus.playing,
        history: newHistory,
        emptyStockDeals: state.emptyStockDeals,
      );
    }

    final newColumns = state.columns.map((c) => c.copy()).toList();
    final source = newColumns[lastEntry.targetColumn];
    final cards = source.removeCards(source.length - lastEntry.cardCount);
    newColumns[lastEntry.sourceColumn].addCards(cards);

    if (lastEntry.wasFaceDown && newColumns[lastEntry.sourceColumn].isNotEmpty) {
      newColumns[lastEntry.sourceColumn].last!.faceUp = false;
    }

    return GameState(
      columns: newColumns,
      stock: List<GameCard>.from(state.stock),
      completedSuits: List<SuitType>.from(state.completedSuits),
      score: state.score - 1,
      elapsedSeconds: state.elapsedSeconds,
      difficulty: state.difficulty,
      status: GameStatus.playing,
      history: newHistory,
      emptyStockDeals: state.emptyStockDeals,
    );
  }
}

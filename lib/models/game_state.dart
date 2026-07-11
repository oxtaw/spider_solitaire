import 'dart:math';
import 'card.dart';
import 'column.dart';

enum Difficulty { oneSuit, twoSuit, fourSuit }

enum GameStatus { playing, won, idle }

class HistoryEntry {
  final int sourceColumn;
  final int targetColumn;
  final int cardCount;
  final bool wasFaceDown;
  final bool isDeckDeal;

  HistoryEntry({
    required this.sourceColumn,
    required this.targetColumn,
    required this.cardCount,
    this.wasFaceDown = false,
    this.isDeckDeal = false,
  });
}

class GameState {
  final List<ColumnState> columns;
  final List<GameCard> stock;
  final List<SuitType> completedSuits;
  final int score;
  final int elapsedSeconds;
  final Difficulty difficulty;
  final GameStatus status;
  final List<HistoryEntry> history;
  final int emptyStockDeals;

  GameState({
    List<ColumnState>? columns,
    List<GameCard>? stock,
    List<SuitType>? completedSuits,
    this.score = 500,
    this.elapsedSeconds = 0,
    this.difficulty = Difficulty.oneSuit,
    this.status = GameStatus.idle,
    List<HistoryEntry>? history,
    this.emptyStockDeals = 0,
  })  : columns = columns ?? List.generate(10, (_) => ColumnState()),
        stock = stock ?? [],
        completedSuits = completedSuits ?? [],
        history = history ?? [];

  bool get isStockEmpty => stock.isEmpty;
  int get stockCount => stock.length ~/ 10;
  bool get canDeal => !isStockEmpty && stockCount > 0;
  bool get isAllColumnsNotEmpty => columns.every((c) => c.isNotEmpty);

  GameState newGame(Difficulty diff) {
    final cols = List.generate(10, (_) => ColumnState());
    final allCards = _generateCards(diff);
    allCards.shuffle(Random());

    int idx = 0;
    for (int col = 0; col < 10; col++) {
      final count = col < 4 ? 6 : 5;
      for (int row = 0; row < count; row++) {
        final card = allCards[idx++];
        card.faceUp = (row == count - 1);
        cols[col].cards.add(card);
      }
    }

    final remaining = allCards.sublist(idx);
    return GameState(
      columns: cols,
      stock: remaining,
      completedSuits: [],
      score: 500,
      elapsedSeconds: 0,
      difficulty: diff,
      status: GameStatus.playing,
      history: [],
      emptyStockDeals: 0,
    );
  }

  static List<GameCard> _generateCards(Difficulty difficulty) {
    final List<SuitType> suits;
    switch (difficulty) {
      case Difficulty.oneSuit:
        suits = [SuitType.spades];
        break;
      case Difficulty.twoSuit:
        suits = [SuitType.spades, SuitType.hearts];
        break;
      case Difficulty.fourSuit:
        suits = SuitType.values.toList();
        break;
    }

    final cards = <GameCard>[];
    for (int deck = 0; deck < 8 ~/ suits.length; deck++) {
      for (final suit in suits) {
        for (final rank in CardRank.values) {
          cards.add(GameCard(suit: suit, rank: rank));
        }
      }
    }
    return cards;
  }
}

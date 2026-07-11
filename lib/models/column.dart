import 'card.dart';

class ColumnState {
  final List<GameCard> cards;

  ColumnState({List<GameCard>? cards}) : cards = cards ?? [];

  int get length => cards.length;
  bool get isEmpty => cards.isEmpty;
  bool get isNotEmpty => cards.isNotEmpty;

  GameCard? get last => cards.isEmpty ? null : cards.last;

  int get faceDownCount => cards.where((c) => !c.faceUp).length;

  int get faceUpCount => cards.where((c) => c.faceUp).length;

  bool canAccept(GameCard card) {
    if (isEmpty) return true;
    final top = last!;
    return card.canStackOn(top);
  }

  bool canAcceptMultiple(List<GameCard> cardsToMove) {
    if (cardsToMove.isEmpty) return false;
    if (isEmpty) return true;
    if (!canAccept(cardsToMove.first)) return false;
    for (int i = 0; i < cardsToMove.length - 1; i++) {
      if (!cardsToMove[i].sameSuit(cardsToMove[i + 1]) ||
          !cardsToMove[i + 1].canStackOn(cardsToMove[i])) {
        return false;
      }
    }
    return true;
  }

  List<GameCard> getMovableCards() {
    if (cards.isEmpty) return [];
    final faceUpIndex = cards.indexWhere((c) => c.faceUp);
    if (faceUpIndex == -1) return [];
    final movable = cards.sublist(faceUpIndex);
    if (movable.length < 2) return movable;
    for (int i = 0; i < movable.length - 1; i++) {
      if (!movable[i].sameSuit(movable[i + 1]) ||
          !movable[i + 1].canStackOn(movable[i])) {
        return movable.sublist(0, i + 1);
      }
    }
    return movable;
  }

  bool hasCompleteRun() {
    if (cards.length < 13) return false;
    final faceUpIndex = cards.indexWhere((c) => c.faceUp);
    if (faceUpIndex == -1) return false;
    if (cards.length - faceUpIndex < 13) return false;
    final suit = cards.last.suit;
    if (cards.last.rank != CardRank.king) return false;
    for (int i = 0; i < 13; i++) {
      final card = cards[cards.length - 13 + i];
      if (!card.faceUp || card.suit != suit || card.value != 12 - i) {
        return false;
      }
    }
    return true;
  }

  List<GameCard> removeCompleteRun() {
    if (!hasCompleteRun()) return [];
    final removed = cards.sublist(cards.length - 13);
    cards.removeRange(cards.length - 13, cards.length);
    if (cards.isNotEmpty && !cards.last.faceUp) {
      cards.last.faceUp = true;
    }
    return removed;
  }

  List<GameCard> removeCards(int index) {
    if (index < 0 || index >= cards.length) return [];
    final removed = cards.sublist(index);
    cards.removeRange(index, cards.length);
    if (cards.isNotEmpty && !cards.last.faceUp) {
      cards.last.faceUp = true;
    }
    return removed;
  }

  void addCards(List<GameCard> newCards) {
    cards.addAll(newCards);
  }

  ColumnState copy() {
    return ColumnState(
      cards: cards.map((c) => GameCard(suit: c.suit, rank: c.rank, faceUp: c.faceUp)).toList(),
    );
  }
}

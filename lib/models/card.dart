enum SuitType { spades, hearts, diamonds, clubs }

enum CardRank { ace, two, three, four, five, six, seven, eight, nine, ten, jack, queen, king }

class GameCard {
  final SuitType suit;
  final CardRank rank;
  bool faceUp;

  GameCard({required this.suit, required this.rank, this.faceUp = false});

  int get value => rank.index;

  String get rankSymbol {
    switch (rank) {
      case CardRank.ace:
        return 'A';
      case CardRank.two:
        return '2';
      case CardRank.three:
        return '3';
      case CardRank.four:
        return '4';
      case CardRank.five:
        return '5';
      case CardRank.six:
        return '6';
      case CardRank.seven:
        return '7';
      case CardRank.eight:
        return '8';
      case CardRank.nine:
        return '9';
      case CardRank.ten:
        return '10';
      case CardRank.jack:
        return 'J';
      case CardRank.queen:
        return 'Q';
      case CardRank.king:
        return 'K';
    }
  }

  String get suitSymbol {
    switch (suit) {
      case SuitType.spades:
        return '♠';
      case SuitType.hearts:
        return '♥';
      case SuitType.diamonds:
        return '♦';
      case SuitType.clubs:
        return '♣';
    }
  }

  bool get isRed => suit == SuitType.hearts || suit == SuitType.diamonds;

  bool get isBlack => suit == SuitType.spades || suit == SuitType.clubs;

  bool canStackOn(GameCard other) {
    return other.value - 1 == value;
  }

  bool sameSuit(GameCard other) => suit == other.suit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameCard &&
          runtimeType == other.runtimeType &&
          suit == other.suit &&
          rank == other.rank &&
          faceUp == other.faceUp;

  @override
  int get hashCode => Object.hash(suit, rank, faceUp);

  @override
  String toString() => '${rankSymbol}${suitSymbol}';
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/card.dart';
import '../../models/game_state.dart';
import '../../providers/game_provider.dart';
import '../widgets/card_widget.dart';
import '../widgets/card_column.dart';
import '../widgets/drag_layer.dart';
import '../theme/app_theme.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final GlobalKey<DragLayerState> _dragLayerKey = GlobalKey();
  final List<GlobalKey> _columnKeys = List.generate(10, (_) => GlobalKey());

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final gameNotifier = ref.read(gameProvider.notifier);

    final screenSize = MediaQuery.of(context).size;
    final cardWidth = screenSize.width / 12;
    final cardHeight = cardWidth * 1.45;
    final stackOffset = screenSize.height > 700 ? 26.0 : 22.0;

    return Scaffold(
      backgroundColor: AppTheme.tableGreen,
      body: SafeArea(
        child: DragLayer(
          key: _dragLayerKey,
          hitTestColumns: (position) => _hitTestColumns(position),
          onDragEnd: (position, targetCol) {
            _handleDragEnd(targetCol);
          },
          child: Column(
            children: [
              _buildScoreBar(gameState, gameNotifier, screenSize),
              Expanded(
                child: _buildGameBoard(
                  gameState,
                  gameNotifier,
                  cardWidth,
                  cardHeight,
                  stackOffset,
                ),
              ),
              _buildBottomBar(gameState, gameNotifier, cardWidth, screenSize),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreBar(GameState state, GameNotifier notifier, Size screenSize) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenSize.width * 0.03,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _showMenuDialog(),
            icon: const Icon(Icons.menu, color: Colors.white70),
          ),
          const Spacer(),
          Text(
            notifier.timeDisplay,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(width: 24),
          Text(
            '${state.score}',
            style: const TextStyle(
              color: AppTheme.gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: state.history.isNotEmpty ? () => notifier.undo() : null,
            icon: Icon(
              Icons.undo,
              color: state.history.isNotEmpty ? Colors.white70 : Colors.white24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameBoard(
    GameState state,
    GameNotifier notifier,
    double cardWidth,
    double cardHeight,
    double stackOffset,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(10, (colIndex) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: CardColumnWidget(
                key: _columnKeys[colIndex],
                columnState: state.columns[colIndex],
                columnIndex: colIndex,
                cardWidth: cardWidth,
                cardHeight: cardHeight,
                stackOffset: stackOffset,
                onCardDragStart: (col, cardIdx, position) {
                  _startDrag(col, cardIdx, state, position);
                },
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomBar(
    GameState state,
    GameNotifier notifier,
    double cardWidth,
    Size screenSize,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenSize.width * 0.03,
        vertical: 8,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildCompletedSuits(state, cardWidth),
          if (state.isStockEmpty)
            const SizedBox(width: cardWidth * 2)
          else
            GestureDetector(
              onTap: () {
                if (state.canDeal && state.isAllColumnsNotEmpty) {
                  notifier.dealCards();
                } else if (!state.isAllColumnsNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All columns must have cards before dealing'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: _buildStockPile(state.stockCount, cardWidth),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedSuits(GameState state, double cardWidth) {
    return SizedBox(
      width: cardWidth * 3,
      height: cardWidth * 1.45,
      child: Row(
        children: [
          for (int i = 0; i < state.completedSuits.length; i++)
            Padding(
              padding: EdgeInsets.only(right: 4),
              child: _buildCompletedSuit(state.completedSuits[i], cardWidth),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedSuit(SuitType suit, double cardWidth) {
    final suitSymbol = {
      SuitType.spades: '♠',
      SuitType.hearts: '♥',
      SuitType.diamonds: '♦',
      SuitType.clubs: '♣',
    }[suit]!;

    final color = (suit == SuitType.hearts || suit == SuitType.diamonds)
        ? AppTheme.redSuit
        : AppTheme.blackSuit;

    return Container(
      width: cardWidth * 0.8,
      height: cardWidth * 1.15,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(cardWidth * 0.06),
        color: AppTheme.cardWhite,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Text(
          suitSymbol,
          style: TextStyle(
            fontSize: cardWidth * 0.35,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildStockPile(int count, double cardWidth) {
    return SizedBox(
      width: cardWidth * 2,
      height: cardWidth * 1.45,
      child: Stack(
        children: [
          for (int i = 0; i < count && i < 5; i++)
            Positioned(
              right: i * 6.0,
              child: Container(
                width: cardWidth,
                height: cardWidth * 1.45,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(cardWidth * 0.08),
                  color: AppTheme.darkGreen,
                  border: Border.all(color: Colors.white38, width: 1.5),
                ),
                child: Center(
                  child: Icon(
                    Icons.spider,
                    size: cardWidth * 0.35,
                    color: Colors.white30,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 0,
            bottom: -4,
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startDrag(int col, int cardIdx, GameState state, Offset position) {
    final movable = state.columns[col].cards.sublist(cardIdx);
    if (movable.isEmpty) return;
    if (!movable.every((c) => c.faceUp)) return;

    _dragLayerKey.currentState?.startDrag(col, cardIdx, movable, position);
  }

  List<int> _hitTestColumns(Offset position) {
    final results = <int>[];
    for (int i = 0; i < 10; i++) {
      final key = _columnKeys[i];
      final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final offset = renderBox.localToGlobal(Offset.zero);
        final size = renderBox.size;
        final rect = Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height + 200);
        if (rect.contains(position)) {
          results.add(i);
        }
      }
    }
    return results;
  }

  void _handleDragEnd(int? targetCol) {
    final dragState = _dragLayerKey.currentState;
    if (dragState == null) return;

    final sourceCol = dragState.sourceCol;
    final cardIndex = dragState.cardIndex;

    if (targetCol != null && targetCol != sourceCol) {
      ref.read(gameProvider.notifier).moveCards(sourceCol, cardIndex, targetCol);
    }
  }

  void _showMenuDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGreen,
        title: const Text('Game Menu', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.white),
              title: const Text('New Game'),
              onTap: () {
                Navigator.pop(context);
                _showDifficultyDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.white),
              title: const Text('Main Menu'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDifficultyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGreen,
        title: const Text('Choose Difficulty', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDifficultyButton('One Suit (Easy)', Difficulty.oneSuit),
            const SizedBox(height: 8),
            _buildDifficultyButton('Two Suits (Medium)', Difficulty.twoSuit),
            const SizedBox(height: 8),
            _buildDifficultyButton('Four Suits (Hard)', Difficulty.fourSuit),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(String label, Difficulty difficulty) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          ref.read(gameProvider.notifier).newGame(difficulty);
        },
        child: Text(label),
      ),
    );
  }
}

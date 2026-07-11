import 'package:flutter/material.dart';
import '../../models/card.dart';
import '../../models/column.dart';
import 'card_widget.dart';

class CardColumnWidget extends StatelessWidget {
  final ColumnState columnState;
  final int columnIndex;
  final double cardWidth;
  final double cardHeight;
  final double stackOffset;
  final bool isDropTarget;
  final bool isValidDrop;
  final void Function(int columnIndex, int cardIndex, Offset globalPosition)? onCardDragStart;

  const CardColumnWidget({
    super.key,
    required this.columnState,
    required this.columnIndex,
    required this.cardWidth,
    required this.cardHeight,
    this.stackOffset = 24,
    this.isDropTarget = false,
    this.isValidDrop = false,
    this.onCardDragStart,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cardWidth,
      child: columnState.isEmpty
          ? _buildEmptySlot()
          : _buildCardStack(),
    );
  }

  Widget _buildEmptySlot() {
    return Container(
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(cardWidth * 0.08),
        border: Border.all(
          color: isDropTarget
              ? (isValidDrop ? Colors.greenAccent : Colors.redAccent)
              : Colors.white24,
          width: isDropTarget ? 2 : 1,
        ),
        color: isDropTarget
            ? (isValidDrop
                ? Colors.greenAccent.withOpacity(0.1)
                : Colors.redAccent.withOpacity(0.1))
            : Colors.transparent,
      ),
    );
  }

  Widget _buildCardStack() {
    final totalHeight = cardHeight + stackOffset * (columnState.length - 1);

    return SizedBox(
      width: cardWidth,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = 0; i < columnState.length; i++)
            Positioned(
              top: i * stackOffset,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: columnState.cards[i].faceUp
                    ? (details) {
                        onCardDragStart?.call(columnIndex, i, details.globalPosition);
                      }
                    : null,
                child: CardWidget(
                  card: columnState.cards[i],
                  width: cardWidth,
                  height: cardHeight,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

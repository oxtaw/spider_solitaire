import 'package:flutter/material.dart';
import '../../models/card.dart';
import 'card_widget.dart';

class DragLayer extends StatefulWidget {
  final Widget child;
  final void Function(int sourceCol, int cardIndex)? onDragStart;
  final void Function(Offset position)? onDragUpdate;
  final void Function(Offset position, int? targetCol)? onDragEnd;
  final List<int> Function(Offset position)? hitTestColumns;

  const DragLayer({
    super.key,
    required this.child,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.hitTestColumns,
  });

  @override
  State<DragLayer> createState() => DragLayerState();
}

class DragLayerState extends State<DragLayer> {
  bool _isDragging = false;
  Offset _dragPosition = Offset.zero;
  List<GameCard> _dragCards = [];
  int _sourceCol = -1;
  int _cardIndex = -1;

  bool get isDragging => _isDragging;
  int get sourceCol => _sourceCol;
  int get cardIndex => _cardIndex;

  void startDrag(int sourceCol, int cardIndex, List<GameCard> cards, Offset position) {
    setState(() {
      _isDragging = true;
      _sourceCol = sourceCol;
      _cardIndex = cardIndex;
      _dragCards = cards;
      _dragPosition = position;
    });
    widget.onDragStart?.call(sourceCol, cardIndex);
  }

  void updateDrag(Offset position) {
    if (!_isDragging) return;
    setState(() {
      _dragPosition = position;
    });
    widget.onDragUpdate?.call(position);
  }

  void endDrag(Offset position) {
    if (!_isDragging) return;

    int? targetCol;
    if (widget.hitTestColumns != null) {
      final candidates = widget.hitTestColumns!(position);
      if (candidates.isNotEmpty) {
        targetCol = candidates.first;
      }
    }

    widget.onDragEnd?.call(position, targetCol);

    setState(() {
      _isDragging = false;
      _dragCards = [];
      _sourceCol = -1;
      _cardIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isDragging)
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerMove: (event) {
                updateDrag(event.position);
              },
              onPointerUp: (event) {
                endDrag(event.position);
              },
              onPointerCancel: (event) {
                endDrag(event.position);
              },
              child: Container(color: Colors.transparent),
            ),
          ),
        if (_isDragging)
          _buildDragFeedback(),
      ],
    );
  }

  Widget _buildDragFeedback() {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth / 12;
    final cardHeight = cardWidth * 1.45;
    final stackOffset = cardHeight * 0.25;

    return Positioned(
      left: _dragPosition.dx - cardWidth / 2,
      top: _dragPosition.dy - (_dragCards.length > 1 ? cardHeight / 2 : cardHeight / 2),
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.85,
          child: SizedBox(
            width: cardWidth,
            height: cardHeight + stackOffset * (_dragCards.length - 1),
            child: Stack(
              children: [
                for (int i = 0; i < _dragCards.length; i++)
                  Positioned(
                    top: i * stackOffset,
                    child: CardWidget(
                      card: _dragCards[i],
                      width: cardWidth,
                      height: cardHeight,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

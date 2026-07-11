import 'package:flutter/material.dart';
import '../../models/card.dart';
import '../theme/app_theme.dart';

class CardWidget extends StatelessWidget {
  final GameCard card;
  final double width;
  final double height;

  const CardWidget({
    super.key,
    required this.card,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (!card.faceUp) {
      return _buildCardBack();
    }
    return _buildCardFront();
  }

  Widget _buildCardBack() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        color: AppTheme.darkGreen,
        border: Border.all(color: Colors.white38, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _CardBackPainter(),
        child: Center(
          child: Icon(
            Icons.spider,
            size: width * 0.4,
            color: Colors.white30,
          ),
        ),
      ),
    );
  }

  Widget _buildCardFront() {
    final color = card.isRed ? AppTheme.redSuit : AppTheme.blackSuit;
    final suitSize = width * 0.28;
    final rankSize = width * 0.22;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        color: AppTheme.cardWhite,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: height * 0.04,
            left: width * 0.06,
            child: _buildCorner(card.rankSymbol, card.suitSymbol, color, rankSize, suitSize),
          ),
          Center(
            child: Text(
              card.suitSymbol,
              style: TextStyle(
                fontSize: width * 0.45,
                color: color,
                height: 1,
              ),
            ),
          ),
          Positioned(
            bottom: height * 0.04,
            right: width * 0.06,
            child: Transform.rotate(
              angle: 3.14159,
              child: _buildCorner(card.rankSymbol, card.suitSymbol, color, rankSize, suitSize),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(String rank, String suit, Color color, double rankSize, double suitSize) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          rank,
          style: TextStyle(
            fontSize: rankSize,
            fontWeight: FontWeight.bold,
            color: color,
            height: 1,
          ),
        ),
        Text(
          suit,
          style: TextStyle(
            fontSize: suitSize,
            color: color,
            height: 1,
          ),
        ),
      ],
    );
  }
}

class _CardBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final margin = size.width * 0.12;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(margin, margin, size.width - margin * 2, size.height - margin * 2),
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(rect, paint);

    final innerMargin = size.width * 0.2;
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(innerMargin, innerMargin, size.width - innerMargin * 2, size.height - innerMargin * 2),
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(innerRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

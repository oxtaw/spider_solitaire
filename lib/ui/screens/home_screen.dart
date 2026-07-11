import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/game_state.dart';
import '../../providers/game_provider.dart';
import 'game_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.tableGreen,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.spider,
              size: 120,
              color: Colors.white.withOpacity(0.8),
            ),
            const SizedBox(height: 16),
            const Text(
              'Spider Solitaire',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Classic Card Game',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 64),
            _buildDifficultyButton(
              context,
              ref,
              'One Suit',
              'Easy',
              Icons.looks_one,
              Difficulty.oneSuit,
            ),
            const SizedBox(height: 16),
            _buildDifficultyButton(
              context,
              ref,
              'Two Suits',
              'Medium',
              Icons.looks_two,
              Difficulty.twoSuit,
            ),
            const SizedBox(height: 16),
            _buildDifficultyButton(
              context,
              ref,
              'Four Suits',
              'Hard',
              Icons.looks_4,
              Difficulty.fourSuit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(
    BuildContext context,
    WidgetRef ref,
    String title,
    String subtitle,
    IconData icon,
    Difficulty difficulty,
  ) {
    return SizedBox(
      width: 280,
      child: ElevatedButton.icon(
        onPressed: () {
          ref.read(gameProvider.notifier).newGame(difficulty);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const GameScreen()),
          );
        },
        icon: Icon(icon),
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

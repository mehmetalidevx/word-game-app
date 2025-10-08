import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:word_game/providers/game_provider.dart';

class LetterTile extends StatelessWidget {
  final String letter;
  final int index;
  
  const LetterTile({
    super.key,
    required this.letter,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    
    if (letter.isEmpty) {
      return const SizedBox(
        width: 50,
        height: 50,
      );
    }
    
    return GestureDetector(
      onTap: () {
        gameProvider.selectLetter(letter, index);
      },
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            letter.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
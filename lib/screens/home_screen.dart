import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:word_game/providers/game_provider.dart';
import 'package:word_game/screens/game_screen.dart';
import 'package:word_game/widgets/gradient_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.8),
              Theme.of(context).colorScheme.secondary.withOpacity(0.9),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Text(
                  'WORD MASTER',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                  ),
                ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.2, end: 0),
                
                const SizedBox(height: 20),
                
                Text(
                  'Challenge Your Vocabulary',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.2, end: 0),
                
                const Spacer(),
                
                Text(
                  'High Score: ${gameProvider.highScore}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(delay: 800.ms),
                
                const SizedBox(height: 40),
                
                GradientButton(
                  onPressed: () {
                    gameProvider.startGame();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const GameScreen()),
                    );
                  },
                  text: 'PLAY NOW',
                ).animate().fadeIn(delay: 1200.ms).scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
                
                const SizedBox(height: 20),
                
                TextButton(
                  onPressed: () {
                    // Show how to play dialog
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('How to Play'),
                        content: const SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('1. Unscramble the letters to form a word'),
                              SizedBox(height: 8),
                              Text('2. Tap on letters to select them'),
                              SizedBox(height: 8),
                              Text('3. Use the hint if you get stuck'),
                              SizedBox(height: 8),
                              Text('4. Complete words to earn points'),
                              SizedBox(height: 8),
                              Text('5. Level up to face harder challenges'),
                              SizedBox(height: 8),
                              Text('6. You have 3 lives and limited time'),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Got it!'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Text(
                    'How to Play',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ).animate().fadeIn(delay: 1600.ms),
                
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
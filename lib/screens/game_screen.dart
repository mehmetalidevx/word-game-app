import 'dart:async';
import 'dart:math'; // pi için import ekliyorum
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:word_game/providers/game_provider.dart';
import 'package:word_game/screens/result_screen.dart';
import 'package:word_game/widgets/letter_tile.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late Timer _timer;
  bool _showHint = false;
  final ConfettiController _confettiController = ConfettiController(duration: const Duration(seconds: 1));
  late AnimationController _shakeController;
  bool _isWrong = false;
  
  @override
  void initState() {
    super.initState();
    _startTimer();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _shakeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isWrong = false;
        });
        _shakeController.reset();
      }
    });
  }
  
  @override
  void dispose() {
    _timer.cancel();
    _confettiController.dispose();
    _shakeController.dispose();
    super.dispose();
  }
  
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      gameProvider.updateTimer();
      
      if (!gameProvider.isPlaying) {
        _timer.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ResultScreen()),
        );
      }
    });
  }
  
  // Kullanıcı giriş satırını oluşturan yardımcı metod - sınıf içine taşıdım
  Widget _buildUserInputRow(GameProvider gameProvider, dynamic currentWord) {
    // BuildContext context parametresi eklemedim çünkü sınıf içinde zaten context var
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < currentWord.word.length; i++)
          Container(
            width: 30,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
            ),
            child: Center(
              child: i < gameProvider.userInput.length
                  ? Text(
                      gameProvider.userInput[i].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
  
  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final currentWord = gameProvider.currentWord;
    
    if (currentWord == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return WillPopScope(
      onWillPop: () async {
        gameProvider.togglePause();
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Quit Game?'),
            content: const Text('Are you sure you want to quit? Your progress will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: () {
                  gameProvider.resetGame();
                  Navigator.pop(context, true);
                },
                child: const Text('QUIT'),
              ),
            ],
          ),
        );
        
        if (!shouldPop!) {
          gameProvider.togglePause();
        }
        
        return shouldPop;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              Icon(
                Icons.timer,
                color: gameProvider.timeLeft <= 10 
                    ? Colors.red 
                    : Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                '${gameProvider.timeLeft}s',
                style: TextStyle(
                  color: gameProvider.timeLeft <= 10 
                      ? Colors.red 
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Row(
                children: List.generate(
                  gameProvider.lives,
                  (index) => const Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: gameProvider.togglePause,
              icon: Icon(
                gameProvider.isPaused ? Icons.play_arrow : Icons.pause,
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    Theme.of(context).colorScheme.secondary.withOpacity(0.2),
                  ],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Level ${gameProvider.level}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Score: ${gameProvider.score}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Hint button
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _showHint = !_showHint;
                          });
                        },
                        icon: Icon(
                          _showHint ? Icons.visibility_off : Icons.lightbulb,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        label: Text(
                          _showHint ? 'Hide Hint' : 'Show Hint',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          elevation: 2,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Hint text
                      if (_showHint)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            currentWord.hint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ).animate().fadeIn(),
                      
                      const Spacer(),
                      
                      // User input display
                      Container(
                        height: 80,
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _isWrong
                            ? AnimatedBuilder(
                                animation: _shakeController,
                                builder: (context, child) {
                                  return Transform.translate(
                                    offset: Offset(
                                      sin(_shakeController.value * 10 * pi) * 10,
                                      0,
                                    ),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        _buildUserInputRow(gameProvider, currentWord),
                                        Icon(
                                          Icons.close,
                                          color: Colors.red,
                                          size: 60,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                            : _buildUserInputRow(gameProvider, currentWord),
                        ),
                      ),
                      
                      // Scrambled letters
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 12,
                        children: List.generate(
                          gameProvider.scrambledLetters.length,
                          (index) => LetterTile(
                            letter: gameProvider.scrambledLetters[index],
                            index: index,
                          ),
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: gameProvider.removeLetter,
                            icon: const Icon(Icons.backspace),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              foregroundColor: Colors.black87,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              bool isCorrect = gameProvider.checkAnswer();
                              if (isCorrect) {
                                _confettiController.play();
                              } else {
                                setState(() {
                                  _isWrong = true;
                                });
                                _shakeController.forward();
                              }
                            },
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Submit'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: gameProvider.skipWord,
                            icon: const Icon(Icons.skip_next),
                            label: const Text('Skip'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              foregroundColor: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                gravity: 0.1,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
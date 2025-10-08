import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:word_game/models/word.dart';
import 'package:word_game/utils/word_list.dart';

class GameProvider extends ChangeNotifier {
  // Game state
  bool _isPlaying = false;
  int _score = 0;
  int _highScore = 0;
  int _level = 1;
  int _lives = 3;
  int _timeLeft = 60;
  bool _isPaused = false;
  
  // Current word data
  Word? _currentWord;
  String _userInput = '';
  List<String> _scrambledLetters = [];
  
  // Getters
  bool get isPlaying => _isPlaying;
  int get score => _score;
  int get highScore => _highScore;
  int get level => _level;
  int get lives => _lives;
  int get timeLeft => _timeLeft;
  bool get isPaused => _isPaused;
  Word? get currentWord => _currentWord;
  String get userInput => _userInput;
  List<String> get scrambledLetters => _scrambledLetters;
  
  GameProvider() {
    _loadHighScore();
  }
  
  // Load high score from local storage
  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('highScore') ?? 0;
    notifyListeners();
  }
  
  // Save high score to local storage
  Future<void> _saveHighScore() async {
    if (_score > _highScore) {
      _highScore = _score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('highScore', _highScore);
    }
  }
  
  // Start a new game
  void startGame() {
    _isPlaying = true;
    _score = 0;
    _level = 1;
    _lives = 3;
    _timeLeft = 60;
    _isPaused = false;
    _userInput = '';
    _generateNewWord();
    notifyListeners();
  }
  
  // Generate a new word for the player to solve
  void _generateNewWord() {
    // Filter words based on current level
    List<Word> levelWords = wordList.where((word) {
      if (_level <= 3) return word.difficulty == 'easy';
      if (_level <= 6) return word.difficulty == 'medium';
      return word.difficulty == 'hard';
    }).toList();
    
    // Select a random word
    final random = Random();
    _currentWord = levelWords[random.nextInt(levelWords.length)];
    
    // Scramble the letters
    _scrambleLetters();
  }
  
  // Scramble the letters of the current word
  void _scrambleLetters() {
    if (_currentWord == null) return;
    
    _scrambledLetters = _currentWord!.word.split('');
    _scrambledLetters.shuffle();
    
    // Make sure the scrambled word is different from the original
    while (_scrambledLetters.join() == _currentWord!.word) {
      _scrambledLetters.shuffle();
    }
  }
  
  // Handle user letter selection
  void selectLetter(String letter, int index) {
    if (_userInput.length < (_currentWord?.word.length ?? 0)) {
      _userInput += letter;
      _scrambledLetters[index] = ''; // Remove the letter from available letters
      notifyListeners();
    }
  }
  
  // Remove the last letter from user input
  void removeLetter() {
    if (_userInput.isNotEmpty) {
      final lastChar = _userInput[_userInput.length - 1];
      _userInput = _userInput.substring(0, _userInput.length - 1);
      
      // Find the first empty slot to put the letter back
      for (int i = 0; i < _scrambledLetters.length; i++) {
        if (_scrambledLetters[i].isEmpty) {
          _scrambledLetters[i] = lastChar;
          break;
        }
      }
      
      notifyListeners();
    }
  }
  
  // Check if the user's answer is correct
  bool checkAnswer() {
    if (_currentWord == null) return false;
    
    bool isCorrect = _userInput.toLowerCase() == _currentWord!.word.toLowerCase();
    
    if (isCorrect) {
      // Calculate points based on word length and difficulty
      int points = _currentWord!.word.length * 10;
      if (_currentWord!.difficulty == 'medium') points *= 2;
      if (_currentWord!.difficulty == 'hard') points *= 3;
      
      _score += points;
      
      // Level up every 3 correct words
      if (_score >= _level * 100) {
        _level++;
        _timeLeft += 15; // Bonus time for leveling up
      }
      
      _generateNewWord();
    } else {
      _lives--;
      if (_lives <= 0) {
        _endGame();
      } else {
        // Yanlış cevap verdiğimizde yeni kelimeye geçmesini sağlıyoruz
        _generateNewWord();
      }
    }
    
    _userInput = '';
    notifyListeners();
    return isCorrect;
  }
  
  // Skip the current word (costs a life)
  void skipWord() {
    _lives--;
    if (_lives <= 0) {
      _endGame();
    } else {
      _userInput = '';
      _generateNewWord();
      notifyListeners();
    }
  }
  
  // Update the timer
  void updateTimer() {
    if (_isPlaying && !_isPaused) {
      _timeLeft--;
      if (_timeLeft <= 0) {
        _endGame();
      }
      notifyListeners();
    }
  }
  
  // Toggle pause state
  void togglePause() {
    _isPaused = !_isPaused;
    notifyListeners();
  }
  
  // End the game
  void _endGame() {
    _isPlaying = false;
    _saveHighScore();
    notifyListeners();
  }
  
  // Reset the game
  void resetGame() {
    _isPlaying = false;
    _score = 0;
    _level = 1;
    _lives = 3;
    _timeLeft = 60;
    _isPaused = false;
    _userInput = '';
    notifyListeners();
  }
}
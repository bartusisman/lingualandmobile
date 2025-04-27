import 'package:flutter/material.dart';
import 'dart:math';

// Removed VocabularyService import - no longer needed here
import 'hangman_figure.dart';
import 'hidden_word.dart';
import 'keyboard.dart';
// Removed fallback_words import - word list is now mandatory
import 'grid_background_painter.dart';
import 'hangman_summary_screen.dart';

class HangmanGameScreen extends StatefulWidget {
  final List<String> wordList; // Mandatory word list from preview screen
  final Map<String, String> wordImageMap; // Map of words to image URLs

  const HangmanGameScreen({
    super.key,
    required this.wordList, // Add constructor parameter
    required this.wordImageMap, // Add image map parameter
  });

  @override
  State<HangmanGameScreen> createState() => _HangmanGameScreenState();
}

class _HangmanGameScreenState extends State<HangmanGameScreen> {
  // Removed VocabularyService instance
  final Random _random = Random();

  // Use the passed word list directly
  late List<String> _currentWordList;
  late Map<String, String> _wordImageMap;
  Set<int> _playedIndices = {};
  List<Map<String, dynamic>> _sessionResults = [];

  late String _wordToGuess = '';
  String? _currentWordImageUrl;
  Set<String> _guessedLetters = {};
  int _incorrectGuesses = 0;
  int _mistakesThisWord = 0;
  final int _maxLives = 6;
  bool _gameWon = false;
  bool _gameLost = false;
  // Removed _isLoadingWords and _errorMessage - handled by preview screen
  bool _sessionEnded = false;

  @override
  void initState() {
    super.initState();
    // Initialize directly with the passed list and image map
    _wordImageMap = widget.wordImageMap;
    _initializeSessionWithWords(widget.wordList);
  }

  // Updated initialization method using the provided list
  void _initializeSessionWithWords(List<String> words) {
    if (!mounted) return;

    // Basic validation of the passed list
    if (words.isEmpty) {
      print("Error: HangmanGameScreen received an empty word list!");
      // Handle this error state appropriately, maybe pop back or show error
      setState(() {
        _sessionEnded = true; // End immediately if no words
        _wordToGuess = "ERROR"; // Placeholder
      });
      // Optionally show a dialog or navigate back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                    title: const Text("Error"),
                    content: const Text("Could not load words for the game."),
                    actions: [
                      TextButton(
                        child: const Text("OK"),
                        onPressed: () => Navigator.of(ctx).popUntil((route) =>
                            route.isFirst), // Pop back to a base screen
                      )
                    ],
                  ));
        }
      });
      return;
    }

    setState(() {
      _currentWordList = List<String>.from(words); // Use the passed list
      _sessionResults = [];
      _playedIndices = {};
      _sessionEnded = false;
    });
    // Start the first word
    _startNextWord();
  }

  // _startNextWord, _handleGuess, _checkGameStatus, _recordResult, _endSession, _isLetter
  // remain largely the same, as they operate on _currentWordList

  void _startNextWord() {
    if (!mounted || _sessionEnded || _currentWordList.isEmpty) return;

    List<int> availableIndices =
        List.generate(_currentWordList.length, (i) => i)
            .where((index) => !_playedIndices.contains(index))
            .toList();

    if (availableIndices.isEmpty) {
      _endSession(wasManuallyEnded: false);
      return;
    }

    int nextIndex = availableIndices[_random.nextInt(availableIndices.length)];
    _playedIndices.add(nextIndex);

    setState(() {
      _wordToGuess = _currentWordList[nextIndex];
      _currentWordImageUrl = _wordImageMap[_wordToGuess];
      _guessedLetters = {};
      _incorrectGuesses = 0;
      _mistakesThisWord = 0;
      _gameWon = false;
      _gameLost = false;
      print("Next Word: $_wordToGuess (Index: $nextIndex)");
    });
    _checkGameStatus();
  }

  void _handleGuess(String letter) {
    if (_gameWon || _gameLost || _wordToGuess.isEmpty || _sessionEnded) return;
    final upperCaseLetter = letter.toUpperCase();
    if (_guessedLetters.contains(upperCaseLetter)) return;

    setState(() {
      _guessedLetters.add(upperCaseLetter);
      if (!_wordToGuess.toUpperCase().contains(upperCaseLetter)) {
        _incorrectGuesses++;
        _mistakesThisWord++;
      }
      _checkGameStatus();
    });
  }

  void _checkGameStatus() {
    if (_wordToGuess.isEmpty || _sessionEnded) return;

    bool wordGuessed = _wordToGuess.toUpperCase().split('').every((char) {
      if (char.trim().isEmpty || !_isLetter(char)) return true;
      return _guessedLetters.contains(char);
    });

    bool wordJustWon = false;
    bool wordJustLost = false;

    if (wordGuessed && !_gameWon) {
      _gameWon = true;
      wordJustWon = true;
      print("Word '$_wordToGuess' guessed! Mistakes: $_mistakesThisWord");
    }
    if (_incorrectGuesses >= _maxLives && !_gameLost) {
      _gameLost = true;
      wordJustLost = true;
      print("Word '$_wordToGuess' lost! Mistakes: $_mistakesThisWord");
    }

    if (wordJustWon || wordJustLost) {
      _recordResult();
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted && !_sessionEnded) {
          _startNextWord();
        }
      });
    }
  }

  bool _isLetter(String s) =>
      s.isNotEmpty &&
      s.toUpperCase().compareTo('A') >= 0 &&
      s.toUpperCase().compareTo('Z') <= 0;

  void _recordResult() {
    _sessionResults.add({
      'word': _wordToGuess,
      'mistakes': _mistakesThisWord,
      'guessed': _gameWon,
    });
    print("Result recorded: ${_sessionResults.last}");
  }

  void _endSession({required bool wasManuallyEnded}) {
    if (!mounted || _sessionEnded) return;
    setState(() {
      _sessionEnded = true;
      print(
          "Session ended (${wasManuallyEnded ? 'manually' : 'automatically'}). Results: $_sessionResults");
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HangmanSummaryScreen(
          sessionResults: _sessionResults,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Simplified build - no loading/error states needed here
    Widget bodyContent;
    if (_sessionEnded && _wordToGuess == "ERROR") {
      // Handle the critical error case where initialization failed
      bodyContent = const Center(
          child: Padding(
        padding: EdgeInsets.all(20.0),
        child: Text("Error: Could not start game.",
            style: TextStyle(color: Colors.red, fontSize: 18),
            textAlign: TextAlign.center),
      ));
    } else if (_sessionEnded) {
      bodyContent = const Center(
          child: Text("Finishing session...", style: TextStyle(fontSize: 18)));
    } else {
      // Game Content
      bodyContent = Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ▸ Top section
            Column(
              children: [
                Text(
                  'Lives Remaining: ${_maxLives - _incorrectGuesses}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.redAccent.shade700,
                  ),
                ),
                const SizedBox(height: 10),

                // Layout for hangman figure and word image
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Hangman figure
                    LayoutBuilder(
                      builder: (ctx, constraints) => HangmanFigure(
                        incorrectGuesses: _incorrectGuesses,
                        size: min(150.0, constraints.maxHeight * 0.25),
                      ),
                    ),

                    // Word image if available
                    if (_currentWordImageUrl != null &&
                        _currentWordImageUrl!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.grey.shade300, width: 2),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              _currentWordImageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: Text(
                                    'Image not available',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 20),
                HiddenWord(
                  key: ValueKey(_wordToGuess),
                  word: _wordToGuess,
                  guessedLetters: _guessedLetters,
                ),
              ],
            ),

            const SizedBox(height: 2),

            // ▸ Keyboard takes **only the remaining space**
            Expanded(
              child: Keyboard(
                key: ValueKey(_wordToGuess + _guessedLetters.toString()),
                onLetterPressed: (_gameWon || _gameLost || _sessionEnded)
                    ? (_) {}
                    : _handleGuess,
                guessedLetters: _guessedLetters,
                wordToGuess: _wordToGuess,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hangman Fun!',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.lightBlue,
        elevation: 5,
        centerTitle: true,
        actions: [
          if (!_sessionEnded) // Show only when game is active
            IconButton(
              icon: const Icon(Icons.exit_to_app, color: Colors.white),
              tooltip: 'End Session',
              onPressed: () => _endSession(wasManuallyEnded: true),
            ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: GridBackgroundPainter(),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: bodyContent,
          ),
        ],
      ),
    );
  }
}

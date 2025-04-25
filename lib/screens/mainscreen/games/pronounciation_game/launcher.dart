import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'game_world.dart';
import '../../../../services/pronounciation_game_service.dart';

class PronunciationGameLauncher extends StatefulWidget {
  final Function(bool didComplete) onGameComplete;
  final String wordToPronounce;

  const PronunciationGameLauncher({
    Key? key,
    required this.onGameComplete,
    required this.wordToPronounce,
  }) : super(key: key);

  @override
  _PronunciationGameLauncherState createState() =>
      _PronunciationGameLauncherState();
}

class _PronunciationGameLauncherState extends State<PronunciationGameLauncher> {
  late FlappyGameWorld _gameWorld;
  int _currentHoleIndex = 0;
  bool _isPassing = false;
  bool _gameComplete = false;
  bool _forceCorrect = false;
  bool _isRecognizing = false;

  // Pronunciation service
  final _pronunciationService = PronunciationGameService();

  @override
  void initState() {
    super.initState();
    _initGame();
    _initSpeechRecognition();
  }

  @override
  void dispose() {
    _pronunciationService.stop();
    super.dispose();
  }

  Future<void> _initSpeechRecognition() async {
    bool available = await _pronunciationService.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition not available on this device'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _initGame() {
    _gameWorld = FlappyGameWorld(
      onStateChanged: (isPassing) {
        setState(() {
          _isPassing = isPassing;
        });
      },
      onHoleCompleted: (holeIndex) {
        setState(() {
          _currentHoleIndex = holeIndex;
        });
      },
      onGameComplete: () {
        setState(() {
          _gameComplete = true;
        });
        widget.onGameComplete(true);
      },
    );
  }

  Future<void> _checkPronunciation() async {
    if (_isRecognizing) return;

    setState(() {
      _isRecognizing = true;
    });

    // Show feedback to user
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Listening...'),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // In debug mode, use the toggle switch
      if (kDebugMode && _forceCorrect) {
        // Show feedback to the user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Debug mode: Correct pronunciation'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );

        // Set the passing state based on the toggle
        _gameWorld.togglePassingState(true);
        setState(() {
          _isRecognizing = false;
        });
        return;
      }

      // Check pronunciation
      final bool isCorrect = await _pronunciationService.checkPronunciation(
        widget.wordToPronounce,
      );

      if (mounted) {
        // Show feedback to the user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isCorrect
                ? 'Good job! Correct pronunciation.'
                : 'Try again! Incorrect pronunciation.'),
            backgroundColor: isCorrect ? Colors.green : Colors.red,
            duration: const Duration(seconds: 1),
          ),
        );

        // Set the passing state based on the pronunciation check
        _gameWorld.togglePassingState(isCorrect);
      }
    } catch (e) {
      print('Error checking pronunciation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRecognizing = false;
        });
      }
    }
  }

  void _handleMicTap() {
    _checkPronunciation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  // Game
                  GameWidget(game: _gameWorld),

                  // Game UI overlay - word to pronounce, progress bar, etc.
                  Positioned(
                    top: 50,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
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
                      child: Column(
                        children: [
                          Text('Pronounce:',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.grey[600])),
                          const SizedBox(height: 8),
                          Text(
                            widget.wordToPronounce,
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: _currentHoleIndex / _gameWorld.totalHoles,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).primaryColor),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Progress: $_currentHoleIndex/${_gameWorld.totalHoles}',
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Instructions
                  Positioned(
                    bottom: 100,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'Tap the mic button and pronounce the word correctly to pass through the gate',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),

                  // Mic button with animation
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: GestureDetector(
                      onTap: _handleMicTap,
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        width: _isRecognizing ? 90 : 80,
                        height: _isRecognizing ? 90 : 80,
                        decoration: BoxDecoration(
                          color: _isRecognizing ? Colors.redAccent : Colors.red,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          _isRecognizing ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: _isRecognizing ? 42 : 36,
                        ),
                      ),
                    ),
                  ),

                  // Toggle button for testing (only in debug mode)
                  if (kDebugMode)
                    Positioned(
                      bottom: 20,
                      left: 20,
                      child: Container(
                        padding: const EdgeInsets.all(12),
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
                          border: Border.all(
                            color: _forceCorrect ? Colors.green : Colors.red,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Test Mode',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Bounce',
                                  style: TextStyle(
                                    color: !_forceCorrect
                                        ? Colors.red
                                        : Colors.grey,
                                    fontWeight: !_forceCorrect
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                Switch(
                                  value: _forceCorrect,
                                  activeColor: Colors.green,
                                  onChanged: (value) {
                                    setState(() {
                                      _forceCorrect = value;
                                    });
                                  },
                                ),
                                Text(
                                  'Pass',
                                  style: TextStyle(
                                    color: _forceCorrect
                                        ? Colors.green
                                        : Colors.grey,
                                    fontWeight: _forceCorrect
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Current: ${_forceCorrect ? "Bird will pass" : "Bird will bounce"}',
                              style: TextStyle(
                                fontSize: 12,
                                color: _forceCorrect
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

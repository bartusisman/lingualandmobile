import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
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
  bool _isRecording = false;

  // Audio recording
  final _audioRecorder = AudioRecorder();
  String? _recordingPath;

  // Pronunciation service
  final _pronunciationService = PronunciationGameService();

  @override
  void initState() {
    super.initState();
    _initGame();
    _initAudioRecorder();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _initAudioRecorder() async {
    final status = await _audioRecorder.hasPermission();
    if (!status) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission is required for this game'),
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

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        // Prepare recording path
        final directory = await getTemporaryDirectory();
        _recordingPath =
            '${directory.path}/pronunciation_${DateTime.now().millisecondsSinceEpoch}.m4a';

        // Configure audio recording
        await _audioRecorder.start(
          RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _recordingPath!,
        );

        setState(() {
          _isRecording = true;
        });
      }
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordingPath = path;
      });

      if (path != null) {
        await _checkPronunciation(path);
      }
    } catch (e) {
      print('Error stopping recording: $e');
      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _checkPronunciation(String audioPath) async {
    // Show loading indicator
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checking pronunciation...'),
          duration: Duration(milliseconds: 800),
        ),
      );
    }

    try {
      // In test mode, use the toggle switch
      if (kDebugMode) {
        bool isCorrect = _forceCorrect;

        // Show feedback to the user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isCorrect
                  ? 'Good job! Correct pronunciation.'
                  : 'Try again! Incorrect pronunciation.'),
              backgroundColor: isCorrect ? Colors.green : Colors.red,
              duration: const Duration(seconds: 1),
            ),
          );
        }

        // Set the passing state based on the pronunciation check
        _gameWorld.togglePassingState(isCorrect);
        return;
      }

      // In production, use the actual pronunciation service
      final result = await _pronunciationService.checkPronunciation(
        File(audioPath),
        widget.wordToPronounce,
      );

      if (result != null && mounted) {
        // Check if pronunciation was correct (you'll need to adjust this based on your API response)
        final bool isCorrect = result['correct'] == true ||
            (result['score'] != null && result['score'] > 0.7);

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
      } else if (mounted) {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error checking pronunciation. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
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
    }
  }

  void _handleMicTap() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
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
                        width: _isRecording ? 90 : 80,
                        height: _isRecording ? 90 : 80,
                        decoration: BoxDecoration(
                          color: _isRecording ? Colors.redAccent : Colors.red,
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
                          _isRecording ? Icons.stop : Icons.mic,
                          color: Colors.white,
                          size: _isRecording ? 42 : 36,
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

import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_world.dart';
import 'package:lingualandfrontend/services/pronounciation_game_service.dart';
import 'package:http/http.dart' as http;

class FlappyPronunciationGame extends StatefulWidget {
  final List<String> wordList;

  const FlappyPronunciationGame({
    Key? key,
    required this.wordList,
  }) : super(key: key);

  @override
  State<FlappyPronunciationGame> createState() =>
      _FlappyPronunciationGameState();
}

class _FlappyPronunciationGameState extends State<FlappyPronunciationGame>
    with SingleTickerProviderStateMixin {
  late final FlappyGameWorld _gameWorld;
  bool _isPassing = false;
  int _failedAttempts = 0;
  int _currentHoleIndex = 0;
  late int _totalHoles;
  final PronunciationGameService _gameService = PronunciationGameService();
  late AnimationController _buttonAnimController;
  bool _isRecognizing = false;

  @override
  void initState() {
    super.initState();
    _initSpeechRecognition();

    if (widget.wordList.isEmpty) {
      print("Error: FlappyPronunciationGame received empty word list!");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
      _totalHoles = 0;
      _gameWorld = FlappyGameWorld(
          onStateChanged: (_) {},
          onHoleCompleted: (_) {},
          onGameComplete: () {});
    } else {
      _totalHoles = widget.wordList.length;
      _gameWorld = FlappyGameWorld(
        onStateChanged: (isPassing) {
          if (mounted) setState(() => _isPassing = isPassing);
        },
        onHoleCompleted: (index) {
          if (mounted) {
            setState(() {
              _currentHoleIndex = index;
              _resetAttempts();          // ← add this line
            });
          }
        },
        onGameComplete: _handleGameComplete,
      );
    }

    _buttonAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  Future<void> _initSpeechRecognition() async {
    await _gameService.initialize();
  }

  void _resetAttempts() => _failedAttempts = 0;

  Future<void> _setFlappyCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('jwt_token');

      await http.post(
        Uri.parse(
            "https://lingualandbackend-development.up.railway.app/auth/set-flappy-completed"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
    } catch (e) {
      print("❌ Sync or fetch error: $e");
    }
  }

  @override
  void dispose() {
    _buttonAnimController.dispose();
    _gameService.stop();
    super.dispose();
  }

  void _handleGameComplete() {
    if (!mounted) return;

    //call the function to set the flappy word completed
    _setFlappyCompleted();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('🎉 Congratulations! 🎉'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'You have successfully completed the pronunciation game!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Image.asset(
                'assets/images/authBackground.png',
                height: 120,
                fit: BoxFit.contain,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleMicTap() async {
    if (_isRecognizing) return;
    setState(() => _isRecognizing = true);
    _buttonAnimController.forward(from: 0);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listening...'), duration: Duration(seconds: 1)),
    );

    try {
      final currentWord = widget.wordList.isNotEmpty
          ? widget.wordList[_currentHoleIndex.clamp(0, widget.wordList.length - 1)]
          : 'error';

      final bool isCorrect = await _gameService.checkPronunciation(currentWord);

      if (!mounted) return;

      if (isCorrect) {
        // ✔️ correct: fly through, reset failures
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Good job! Correct pronunciation.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ));
        _resetAttempts();
        _gameWorld.processCorrectPronunciation();
      } else {
        // ❌ incorrect: count failure
        _failedAttempts++;

        print("number of failed attempts is: " + _failedAttempts);

        if (_failedAttempts >= 3) {
          // reached the limit → notify & skip
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('That\'s 3 tries. Let\'s move on to the next word!'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ));
          print("failures reached 3");
          _resetAttempts();
          _gameWorld.processCorrectPronunciation();   // treat as “pass”
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Try again! Incorrect pronunciation.  ($_failedAttempts/3)'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 1),
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isRecognizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.wordList.isEmpty) {
      return const Scaffold(body: Center(child: Text("Error loading words.")));
    }

    String currentWord = "Loading...";
    if (_currentHoleIndex < widget.wordList.length) {
      currentWord = widget.wordList[_currentHoleIndex];
    } else if (widget.wordList.isNotEmpty) {
      currentWord = widget.wordList.last;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Flappy Pronunciation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: GameWidget(game: _gameWorld),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Pronounce:',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentWord,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value:
                          _totalHoles > 0 ? _currentHoleIndex / _totalHoles : 0,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _currentHoleIndex >= _totalHoles
                            ? Colors.green
                            : Colors.blue,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Progress: $_currentHoleIndex/$_totalHoles',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 100,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Text(
                'Tap the mic button to\npass through the gate',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: 80,
            child: AnimatedBuilder(
              animation: _buttonAnimController,
              builder: (context, child) {
                final scale = 1.0 + _buttonAnimController.value * 0.3;
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: GestureDetector(
                onTap: _handleMicTap,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecognizing ? Colors.redAccent : Colors.red,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecognizing ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                    size: 35,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

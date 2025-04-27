import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:lingualandfrontend/components/voice_recognition_component.dart';
import 'package:lingualandfrontend/services/vocabulary_service.dart';
import 'package:lingualandfrontend/services/audio_player_service.dart';
import '../hangman_game/hangman_words.dart' as fallback_words;
import 'robot_animation.dart';

class VoiceGame extends StatefulWidget {
  const VoiceGame({Key? key}) : super(key: key);

  @override
  State<VoiceGame> createState() => _VoiceGameState();
}

class _VoiceGameState extends State<VoiceGame> with TickerProviderStateMixin {
  final VocabularyService _vocabularyService = VocabularyService();
  final AudioPlayerService _audioPlayerService = AudioPlayerService();

  // Create controllers for each robot instance
  final testRobotController = AnimatedRobotController();
  final gameRobotController = AnimatedRobotController();

  // Animation controller for scene scrolling
  AnimationController? _sceneController;
  Animation<double>? _sceneAnimation;

  // Track game scene state
  bool _gameSceneActive = false;
  bool _animationInProgress = false;
  int _obstacleSetIndex = 0;
  List<Widget> _obstacles = [];

  // Position of the robot
  double _robotPositionLeft = 50.0;
  bool _resetSceneAfterAnimation = false;

  // Gap configuration for obstacles
  final double _obstacleGapHeight = 150.0;
  final double _obstacleWidth = 100.0;
  final double _obstacleHeight = 120.0;

  // Initial obstacle position
  final double _initialObstaclePosition = 250.0;

  // Jump configuration
  final double _jumpHeight = 155.0; // Increased jump height by 15px to 155px
  final double _horizontalJumpDistance = 200.0; // Distance to jump horizontally



  Future<List<String>>? _wordsFuture;
  bool _permissionsGranted = false;
  bool _gameStarted = false;
  int _currentWordIndex = 0;
  int _score = 0;
  bool _gameCompleted = false;
  List<String> _wordList = [];

  // Current robot state for test view
  String _currentRobotState = 'idle';

  // Statistics tracking
  Map<int, int> _wordAttempts = {}; // Track attempts per word
  Map<int, Duration> _wordDurations = {}; // Track time spent on each word
  DateTime? _wordStartTime; // Track when user started current word
  DateTime? _gameStartTime; // Track when game started
  Duration _totalGameTime = Duration.zero; // Total time spent in game

  // Music control state
  bool _isMusicEnabled = true;

  @override
  void initState() {
    super.initState();
    _wordsFuture = _fetchWords();
    _checkPermissions();

    // Initialize audio service without playing music yet
    _initializeAudio(autoplay: false);

    // Initialize scene controller immediately to avoid null issues
    _initSceneController();
  }

  void _skipToNextWord() {
    // store how long the learner spent on the current word
    if (_wordStartTime != null) {
      _wordDurations[_currentWordIndex] =
          DateTime.now().difference(_wordStartTime!);
    }

    setState(() {
      if (_currentWordIndex < _wordList.length - 1) {
        _currentWordIndex++;                 // go to next word
        _wordAttempts[_currentWordIndex] = 0; // restart attempt counter
        _wordStartTime = DateTime.now();      // restart timer
      } else {
        // all words done → finish the game
        if (_gameStartTime != null) {
          _totalGameTime = DateTime.now().difference(_gameStartTime!);
        }
        _gameCompleted = true;
      }
    });
  }

  // Initialize scene controller
  void _initSceneController() {
    // If already initialized, dispose first
    _sceneController?.dispose();

    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(
          milliseconds: 5000), // Slower scrolling for better effect
    );

    _sceneAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _sceneController!,
      curve: Curves.linear,
    ));

    // Add listener to reset scene after animation completes
    _sceneController!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _sceneController!.reset();

        if (_resetSceneAfterAnimation) {
          // Move to next word after successful animation
          Future.delayed(const Duration(milliseconds: 500), () {
            _handlePronunciationResult(true);
            _resetGameScene();
            setState(() {
              _robotPositionLeft = 50.0; // Reset position
              _resetSceneAfterAnimation = false;
            });
          });
        } else if (!_animationInProgress) {
          setState(() {
            _robotPositionLeft = 50.0; // Reset position
            _gameSceneActive = true; // Keep obstacles visible
          });
        }
      }
    });
  }

  Future<void> _initializeAudio({bool autoplay = false}) async {
    await _audioPlayerService.initialize();

    // Only play music if autoplay is true
    if (autoplay) {
      // Use the soundtrack.mp3 file that was added to the assets/audio folder
      _audioPlayerService.playBackgroundMusic('assets/audio/soundtrack.mp3');
      // Lower the volume by 50% (default is 0.5, so 50% of that is 0.25)
      await _audioPlayerService.setVolume(0.25);
    }
  }

  @override
  void dispose() {
    _sceneController?.dispose();
    _audioPlayerService.dispose();
    super.dispose();
  }

  // Create obstacle set with a gap between them
  List<Widget> _createObstacleSet(
      double screenWidth, double screenHeight, int index) {
    // Calculate vertical position of the gap
    // Position the gap at a level that aligns with the character's jump arc
    double gapPosition = screenHeight * 0.5;

    // Use initial position for first obstacle set
    double obstaclePosition = index == 0
        ? _initialObstaclePosition
        : screenWidth + (index * screenWidth * 0.8);

    // Create obstacle pairs with a gap between them
    return [
      // Top obstacle (downwards facing)
      Positioned(
        top: 0,
        left: obstaclePosition,
        height: gapPosition - (_obstacleGapHeight / 2),
        width: _obstacleWidth,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
          child: Image.asset(
            'assets/obstacles/obstacle_downwards.png',
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: BoxDecoration(
                color: Colors.red.shade300,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: const Center(
                child: Text(
                  '↓ OBSTACLE ↓',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),

      // Bottom obstacle (upwards facing)
      Positioned(
        bottom: 0,
        left: obstaclePosition,
        height: screenHeight - gapPosition - (_obstacleGapHeight / 2),
        width: _obstacleWidth,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          child: Image.asset(
            'assets/obstacles/obstacle_upwards.png',
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: BoxDecoration(
                color: Colors.green.shade300,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: const Center(
                child: Text(
                  '↑ OBSTACLE ↑',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  // Reset game scene to original state
  void _resetGameScene() {
    _sceneController?.reset();
    setState(() {
      _gameSceneActive = true; // Keep obstacles visible
      _animationInProgress = false;
      _robotPositionLeft = 50.0; // Reset position
    });
  }

  // Start scene animation
  void _startGameScene() {
    // Ensure controller is initialized
    if (_sceneController == null || !_sceneController!.isAnimating) {
      _initSceneController();
    }

    setState(() {
      _gameSceneActive = true;
      _animationInProgress = true;
      _obstacleSetIndex = 0;
    });

    // Make sure the controller is in the right state
    _sceneController!.reset();
    _sceneController!.forward(from: 0.0);
  }

  // Handle pronunciation result with obstacle interaction
  void _handlePronunciationWithGameScene(bool isCorrect) {
    if (_animationInProgress) return;

    // Track attempts for current word
    _wordAttempts[_currentWordIndex] =
        (_wordAttempts[_currentWordIndex] ?? 0) + 1;

    setState(() {
      _gameSceneActive = true;
      _animationInProgress = true;
    });

    if (isCorrect) {
      // Calculate position for jump to align with gap
      final screenHeight = MediaQuery.of(context).size.height * 0.6;
      final gapPosition = screenHeight * 0.5;

      // Record time spent on this word
      if (_wordStartTime != null) {
        _wordDurations[_currentWordIndex] =
            DateTime.now().difference(_wordStartTime!);
      }

      // Start scene scrolling with success jump
      _startGameScene();

      // Configure jump to go through the gap
      gameRobotController.configureJump(
          height: _jumpHeight,
          horizontalDistance: _horizontalJumpDistance,
          duration: const Duration(milliseconds: 1200));

      gameRobotController.jumpSuccessAnimation();

      // Set flag to move to next word after animation
      _resetSceneAfterAnimation = true;

      // After successful jump, move character forward
      Future.delayed(const Duration(milliseconds: 1500), () {
        setState(() {
          _robotPositionLeft =
              _horizontalJumpDistance; // Move forward to obstacle location
        });

        // Show happy state
        Future.delayed(const Duration(milliseconds: 500), () {
          gameRobotController.setHappy();
        });
      });
    } else {
      // Show game scene for fail jump
      // A -- track the new failure  ------------------------------
      final attempts = _wordAttempts[_currentWordIndex]!; // value was incremented at the top

      // B -- give the learner three chances, then move on --------
      if (attempts >= 5) {
        // brief feedback
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nice try! Let’s practise the next word.'),
            duration: Duration(seconds: 2),
          ),
        );

        _skipToNextWord();   // ← advance without points
        _resetGameScene();   // reset the visuals
        return;              // quit the rest of the fail-animation code
      }

      // C -- normal “failed-but-still-have-chances” animation ----
      setState(() {
        _gameSceneActive = true;
      });

      gameRobotController.configureJump(
          height: _jumpHeight * 0.7,
          horizontalDistance: _horizontalJumpDistance * 0.5,
          duration: const Duration(milliseconds: 800));

      gameRobotController.jumpFailAnimation();

      Future.delayed(const Duration(milliseconds: 2500), () {
        _resetGameScene();
        setState(() => _animationInProgress = false);
      });
    }
  }

  Future<void> _checkPermissions() async {
    final microphoneStatus = await Permission.microphone.status;
    final speechStatus = await Permission.speech.status;

    setState(() {
      _permissionsGranted =
          microphoneStatus.isGranted && speechStatus.isGranted;
    });

    if (!_permissionsGranted) {
      _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.microphone,
      Permission.speech,
    ].request();

    setState(() {
      _permissionsGranted = statuses[Permission.microphone]!.isGranted &&
          statuses[Permission.speech]!.isGranted;
    });
  }

  Future<List<String>> _fetchWords() async {
    List<String> words =
        await _vocabularyService.getWordsForCurrentUserModule();
    if (words.isEmpty) {
      print("Voice Game: No words from service, using fallback.");
      words = fallback_words.getWordList();
      if (words.isEmpty) {
        throw Exception("Failed to load any words for the game.");
      }
    }
    return words;
  }

  void _startGame(List<String> words) {
    setState(() {
      _gameStarted = true;
      _wordList = words;
      _currentWordIndex = 0;
      _score = 0;
      _gameCompleted = false;
      _gameSceneActive = true; // Make obstacles visible at start
      _robotPositionLeft = 50.0; // Initial position

      // Reset statistics
      _wordAttempts = {};
      _wordDurations = {};
      _gameStartTime = DateTime.now();
      _wordStartTime = DateTime.now();

      // Initialize attempts counter for first word
      _wordAttempts[0] = 0;
    });

    // Start background music when game starts
    _audioPlayerService.playBackgroundMusic('assets/audio/soundtrack.mp3');
    _audioPlayerService.setVolume(0.25);
  }

  void _handlePronunciationResult(bool isCorrect) {
    if (isCorrect) {
      setState(() {
        _score += 10;
        if (_currentWordIndex < _wordList.length - 1) {
          _currentWordIndex++;

          // Initialize counter for new word
          _wordAttempts[_currentWordIndex] = 0;

          // Reset word start time for new word
          _wordStartTime = DateTime.now();
        } else {
          // Game completed - calculate total time
          if (_gameStartTime != null) {
            _totalGameTime = DateTime.now().difference(_gameStartTime!);
          }
          _gameCompleted = true;
        }
      });
    }
  }

  void _resetGame() {
    setState(() {
      _currentWordIndex = 0;
      _score = 0;
      _gameCompleted = false;
    });
  }

  void _exitGame() {
    // Pause music when exiting
    _audioPlayerService.pauseBackgroundMusic();

    setState(() {
      _gameStarted = false;
    });
  }

  // Add a method to finish the game early and show statistics
  void _finishGameEarly() {
    // Calculate total time spent in game
    if (_gameStartTime != null) {
      _totalGameTime = DateTime.now().difference(_gameStartTime!);
    }

    // Set game as completed to show the statistics screen
    setState(() {
      _gameCompleted = true;
    });
  }

  // Create a sized robot widget with a controller
  Widget _createRobot({
    required double size,
    double? jumpHeight,
    required AnimatedRobotController controller,
  }) {
    return AnimatedRobot(
      size: size,
      jumpHeight:
          jumpHeight ?? _jumpHeight, // Use custom jump height or default
      transitionDuration: const Duration(milliseconds: 600),
      controller: controller,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Comment out the debug mode and enable the actual game
    if (false) {
      return _buildRobotTestView();
    }

    if (!_gameStarted) {
      return _buildOnboardingScreen();
    }

    if (_gameCompleted) {
      return _buildGameCompletedScreen();
    }

    return _buildGameScreen();
  }

  // Test view to display all robot animations
  Widget _buildRobotTestView() {
    // Local reference to the robot for this screen
    AnimatedRobot? testRobot;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Robot Animation Test'),
        backgroundColor: Colors.purple,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              'Current State: $_currentRobotState',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Add animated robot with enhanced animation demo (larger for test)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: _createRobot(
                  size: 200, jumpHeight: 100, controller: testRobotController),
            ),
            const SizedBox(height: 20),

            // Robot action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildActionButton(
                    'Jump',
                    Colors.blue,
                    Icons.height,
                    () {
                      // Simple jump animation
                      testRobotController.jumpRobot();
                      setState(() => _currentRobotState = 'jumping');
                      Future.delayed(const Duration(milliseconds: 800), () {
                        setState(() => _currentRobotState = 'idle');
                      });
                    },
                  ),
                  _buildActionButton(
                    'Success Jump',
                    Colors.green,
                    Icons.check_circle,
                    () {
                      // Jump success animation sequence
                      testRobotController.jumpSuccessAnimation();
                      setState(() => _currentRobotState = 'success sequence');
                    },
                  ),
                  _buildActionButton(
                    'Fail Jump',
                    Colors.red,
                    Icons.cancel,
                    () {
                      // Jump fail animation sequence
                      testRobotController.jumpFailAnimation();
                      setState(() => _currentRobotState = 'fail sequence');
                    },
                  ),
                  _buildActionButton(
                    'Happy',
                    Colors.green,
                    Icons.sentiment_satisfied_alt,
                    () {
                      // Trigger robot animation
                      testRobotController.setHappy();
                      setState(() => _currentRobotState = 'happy');
                    },
                  ),
                  _buildActionButton(
                    'Angry',
                    Colors.red,
                    Icons.sentiment_very_dissatisfied,
                    () {
                      // Trigger robot animation
                      testRobotController.setAngry();
                      setState(() => _currentRobotState = 'angry');
                    },
                  ),
                  _buildActionButton(
                    'Reset',
                    Colors.purple,
                    Icons.refresh,
                    () {
                      // Trigger robot animation
                      testRobotController.resetToIdle();
                      setState(() => _currentRobotState = 'idle');
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Obstacle Demo',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            // Obstacle buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildActionButton(
                    'Show Obstacles',
                    Colors.orange,
                    Icons.arrow_circle_right,
                    () {
                      setState(() {
                        _gameSceneActive = true;
                      });
                    },
                  ),
                  _buildActionButton(
                    'Hide Obstacles',
                    Colors.blueGrey,
                    Icons.clear,
                    () {
                      setState(() {
                        _gameSceneActive = false;
                      });
                    },
                  ),
                  _buildActionButton(
                    'Jump Through',
                    Colors.teal,
                    Icons.travel_explore,
                    () {
                      _startGameScene();
                      testRobotController.jumpSuccessAnimation();
                    },
                  ),
                  _buildActionButton(
                    'Jump & Fail',
                    Colors.deepOrange,
                    Icons.block,
                    () {
                      setState(() {
                        _gameSceneActive = true;
                      });
                      testRobotController.jumpFailAnimation();
                    },
                  ),
                ],
              ),
            ),

            // Demo stage with obstacles
            Container(
              margin: const EdgeInsets.all(16),
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  // Sky background
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.lightBlue.shade200,
                          Colors.blue.shade100
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  // Simple clouds
                  Positioned(
                    top: 20,
                    left: 20,
                    child: _buildCloud(50),
                  ),
                  Positioned(
                    top: 50,
                    right: 80,
                    child: _buildCloud(40),
                  ),

                  // Ground
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 30,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.brown.shade600,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  // Game scene
                  if (_gameSceneActive)
                    AnimatedBuilder(
                      animation: _sceneController ??
                          AnimationController(
                              vsync: this, duration: Duration.zero),
                      builder: (context, child) {
                        final baseOffset = 250.0;
                        final screenWidth = 330.0; // Approximate demo width
                        final animValue = _sceneAnimation?.value ?? 0.0;

                        return Stack(
                          children: [
                            // Grass sections
                            ...List.generate(3, (index) {
                              double startPos = index * 120.0;
                              double offset = startPos - (animValue * 350);
                              if (offset < -150) {
                                offset += 360;
                              }

                              return Positioned(
                                bottom: 30,
                                left: offset,
                                width: 120,
                                height: 15,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade700,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                              );
                            }),

                            // Obstacles
                            ..._createObstacleSet(screenWidth, 220, 0)
                                .map((obstacle) => AnimatedBuilder(
                                      animation: _sceneController ??
                                          AnimationController(
                                              vsync: this,
                                              duration: Duration.zero),
                                      builder: (context, child) {
                                        // Cast to Positioned to access properties
                                        final pos = obstacle as Positioned;
                                        // Calculate new left position based on animation
                                        final newLeft =
                                            (pos.left! - (screenWidth * 0.5)) -
                                                (animValue * screenWidth * 1.2);

                                        return Positioned(
                                          top: pos.top,
                                          bottom: pos.bottom,
                                          left: newLeft,
                                          width: pos.width != null
                                              ? pos.width! * 0.8
                                              : null,
                                          height: pos.height != null
                                              ? pos.height! * 0.8
                                              : null,
                                          child: pos.child,
                                        );
                                      },
                                    )),
                          ],
                        );
                      },
                    ),

                  // Robot in test view
                  Positioned(
                    bottom: 30, // Position on the ground
                    child: _createRobot(
                        size: 100,
                        jumpHeight: 60,
                        controller: testRobotController),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Robot Images Reference',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            // Display images in a row with scrolling
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildRobotImageCard(
                      'Angry Robot', 'assets/robots/angry_robot.png'),
                  _buildRobotImageCard(
                      'Happy Robot', 'assets/robots/happy_robot.png'),
                  _buildRobotImageCard(
                      'Idle Robot', 'assets/robots/idle_robot.png'),
                  _buildRobotImageCard(
                      'Jumping Robot', 'assets/robots/jumping_robot.png'),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper to build action button
  Widget _buildActionButton(
      String label, Color color, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildRobotImageCard(String label, String imagePath) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Image.asset(
              imagePath,
              width: 100,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                print('Error loading image $imagePath: $error');
                return Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Text(
                      'Error\nLoading\nImage',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronunciation'),
        backgroundColor: Colors.purple,
        centerTitle: true,
        actions: [
          _buildMusicToggleButton(),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: _wordsFuture,
        builder: (context, snapshot) {
          // Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // Error State
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'Error loading words: ${snapshot.error}\nPlease try again later.',
                  style: const TextStyle(color: Colors.red, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // No Data State
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No words found for this module.',
                  style: TextStyle(fontSize: 18)),
            );
          }

          // Data Loaded State
          final words = snapshot.data!;
          final theme = Theme.of(context);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pronunciation Practice',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  'Improve your pronunciation skills by saying each word correctly!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 30),
                Card(
                  elevation: 3,
                  color: Colors.purple.shade50,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Game Rules:',
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.purple.shade700),
                        ),
                        const SizedBox(height: 10),
                        _buildRulePoint('Words will be shown one by one.'),
                        _buildRulePoint(
                            'Tap the microphone button and pronounce the word.'),
                        _buildRulePoint(
                            'If correct, you move to the next word and earn points.'),
                        _buildRulePoint(
                            'Complete all words (${words.length}) to win!'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Your words for this round:',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.purple.shade100),
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    alignment: WrapAlignment.center,
                    children: words
                        .map((word) => Chip(
                              label: Text(word),
                              backgroundColor: Colors.purple.shade100,
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow, size: 24),
                  label: const Text('Start Game'),
                  onPressed: () {
                    _startGame(words);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 15),
                    textStyle: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (!_permissionsGranted)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Microphone permission required',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _requestPermissions,
                          child: const Text('Grant Permissions'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameScreen() {
    if (_wordList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Voice Game')),
        body: const Center(child: Text("Error: No words available")),
      );
    }

    // Get current word
    String currentWord = _wordList[_currentWordIndex];

    // Local reference to the robot for this screen
    AnimatedRobot? gameRobot;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Pronunciation Game'),
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _exitGame,
        ),
        actions: [
          _buildMusicToggleButton(),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _finishGameEarly,
            tooltip: 'Finish Game',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Progress tracker
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Word ${_currentWordIndex + 1}/${_wordList.length}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Score: $_score',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Progress indicator
              LinearProgressIndicator(
                value: _wordList.isEmpty
                    ? 0
                    : _currentWordIndex / _wordList.length,
                backgroundColor: Colors.grey[200],
                color: Colors.purple,
                minHeight: 8,
              ),

              // Game area
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Game background
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.lightBlue.shade200,
                            Colors.blue.shade100
                          ],
                        ),
                      ),
                    ),

                    // Clouds background (static)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                        ),
                        child: Stack(
                          children: [
                            // Multiple clouds as decoration
                            Positioned(
                              top: 20,
                              left: 20,
                              child: _buildCloud(70),
                            ),
                            Positioned(
                              top: 60,
                              right: 80,
                              child: _buildCloud(50),
                            ),
                            Positioned(
                              top: 150,
                              left: 180,
                              child: _buildCloud(60),
                            ),
                            Positioned(
                              top: 100,
                              right: 30,
                              child: _buildCloud(40),
                            ),
                            Positioned(
                              top: 200,
                              left: 80,
                              child: _buildCloud(45),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Ground (bottom)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 40,
                      child: Container(
                        color: Colors.brown.shade600,
                      ),
                    ),

                    // Grass (scrolling on ground)
                    ...List.generate(5, (index) {
                      double startPos =
                          index * (MediaQuery.of(context).size.width / 2);
                      double offset = startPos;
                      if (_sceneAnimation != null &&
                          _sceneController != null &&
                          _sceneController!.isAnimating) {
                        offset = startPos -
                            (_sceneAnimation!.value *
                                MediaQuery.of(context).size.width *
                                1.5);
                        // Loop the grass elements
                        if (offset < -MediaQuery.of(context).size.width) {
                          offset += MediaQuery.of(context).size.width * 2.5;
                        }
                      }

                      return Positioned(
                        bottom: 40,
                        left: offset,
                        width: MediaQuery.of(context).size.width / 2,
                        height: 20,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                          ),
                        ),
                      );
                    }),

                    // Game scene (static or scrolling elements)
                    if (_gameSceneActive)
                      Stack(
                        children: [
                          // Static obstacles (when idle)
                          if (!_sceneController!.isAnimating)
                            ..._createObstacleSet(
                                MediaQuery.of(context).size.width,
                                MediaQuery.of(context).size.height * 0.6,
                                0),

                          // Animated obstacles (when moving)
                          if (_sceneController!.isAnimating)
                            ..._createObstacleSet(
                                    MediaQuery.of(context).size.width,
                                    MediaQuery.of(context).size.height * 0.6,
                                    0)
                                .map((obstacle) => AnimatedBuilder(
                                      animation: _sceneController!,
                                      builder: (context, child) {
                                        // Cast to Positioned to access properties
                                        final pos = obstacle as Positioned;
                                        // Calculate new left position based on animation
                                        final newLeft = pos.left! -
                                            (_sceneAnimation!.value *
                                                MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                1.5);

                                        // Return new positioned widget with updated position
                                        return Positioned(
                                          top: pos.top,
                                          bottom: pos.bottom,
                                          left: newLeft,
                                          width: pos.width,
                                          height: pos.height,
                                          child: pos.child,
                                        );
                                      },
                                    )),
                        ],
                      ),

                    // Main game content (robot and pronunciation component)
                    Column(
                      children: [
                        // Voice recognition component at the top
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 15.0),
                          child: VoiceRecognitionComponent(
                            targetWord: currentWord,
                            onPronunciationResult: (isCorrect) {
                              _handlePronunciationWithGameScene(isCorrect);
                            },
                            inactiveColor: Colors.purple,
                            onMicPress: () {
                              // Pause music when mic is pressed
                              _audioPlayerService.pauseBackgroundMusic();
                            },
                            onMicRelease: () {
                              // Resume music when mic is released (if music is enabled)
                              if (_isMusicEnabled) {
                                _audioPlayerService.resumeBackgroundMusic();
                              }
                            },
                          ),
                        ),

                        // Bottom area for robot and ground
                        Expanded(
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              // Robot animation - positioned at the bottom left with animation
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 800),
                                curve: Curves.easeInOut,
                                bottom: 40, // Position right above the ground
                                left: _robotPositionLeft, // Animated position
                                child: _createRobot(
                                    size: 75, // Half the original size
                                    controller: gameRobotController),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Word list
              Container(
                height: 140,
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Road with connecting lines
                    Positioned.fill(
                      child: CustomPaint(
                        painter: RoadPainter(
                          wordCount: _wordList.length,
                          currentIndex: _currentWordIndex,
                        ),
                      ),
                    ),
                    // Words in circles
                    AnimatedList(
                      key: GlobalKey<AnimatedListState>(),
                      scrollDirection: Axis.horizontal,
                      initialItemCount: _wordList.length - _currentWordIndex,
                      itemBuilder: (context, index, animation) {
                        // Calculate the actual index in the word list
                        final actualIndex = index + _currentWordIndex;

                        // Only show current and future words
                        if (actualIndex < _currentWordIndex) {
                          return const SizedBox.shrink();
                        }

                        return SlideTransition(
                          position: animation.drive(
                            Tween<Offset>(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ).chain(CurveTween(curve: Curves.easeOutCubic)),
                          ),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 15.0),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Word in circle
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: actualIndex == _currentWordIndex
                                          ? Colors.purple
                                          : actualIndex < _currentWordIndex
                                              ? Colors.green
                                              : Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.3),
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _wordList[actualIndex],
                                      style: TextStyle(
                                        color: actualIndex ==
                                                    _currentWordIndex ||
                                                actualIndex < _currentWordIndex
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight:
                                            actualIndex == _currentWordIndex
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  // Word number
                                  const SizedBox(height: 4),
                                  Text(
                                    '${actualIndex + 1}',
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCompletedScreen() {
    // Calculate statistics
    int totalAttempts =
        _wordAttempts.values.fold(0, (sum, attempts) => sum + attempts);
    double avgAttemptsPerWord = totalAttempts / _wordList.length;
    int maxAttempts = _wordAttempts.values
        .fold(0, (max, attempts) => attempts > max ? attempts : max);
    int perfectWords =
        _wordAttempts.values.where((attempts) => attempts == 1).length;
    double perfectRate = perfectWords / _wordList.length * 100;

    // Format durations
    String formatDuration(Duration duration) {
      return '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Completed'),
        backgroundColor: Colors.purple,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.celebration,
                  size: 80,
                  color: Colors.amber,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Congratulations!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You completed all ${_wordList.length} words',
                  style: const TextStyle(fontSize: 18),
                ),
                Text(
                  'Total time: ${formatDuration(_totalGameTime)}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),

                // Score card
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Score Summary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(color: Colors.green),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_score',
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'POINTS',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Performance statistics
                      _buildStatisticRow(
                        'Perfect Pronunciations',
                        '$perfectWords/${_wordList.length} (${perfectRate.toStringAsFixed(0)}%)',
                        Icons.record_voice_over,
                      ),
                      _buildStatisticRow(
                        'Average Attempts',
                        avgAttemptsPerWord.toStringAsFixed(1),
                        Icons.repeat,
                      ),
                      _buildStatisticRow(
                        'Most Challenging Word',
                        _findMostChallengingWord(),
                        Icons.priority_high,
                      ),
                    ],
                  ),
                ),

                // Word-by-word breakdown
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Word-by-Word Performance',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                      ),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _wordList.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: Colors.grey.shade200,
                        ),
                        itemBuilder: (context, index) {
                          int attempts = _wordAttempts[index] ?? 0;
                          Duration duration =
                              _wordDurations[index] ?? Duration.zero;
                          bool isPerfect = attempts == 1;

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isPerfect
                                  ? Colors.green
                                  : (attempts <= 3
                                      ? Colors.orange
                                      : Colors.red),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              _wordList[index],
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                                '${attempts} attempt${attempts != 1 ? 's' : ''}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatDuration(duration),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Icon(
                                  isPerfect
                                      ? Icons.check_circle
                                      : Icons.info_outline,
                                  color:
                                      isPerfect ? Colors.green : Colors.orange,
                                  size: 16,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _resetGame,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 5),
                    ElevatedButton.icon(
                      onPressed: _exitGame,
                      icon: const Icon(Icons.home),
                      label: const Text('Main Menu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper to build statistic row
  Widget _buildStatisticRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.purple, size: 20),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[800],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 4,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  // Find the word that took the most attempts
  String _findMostChallengingWord() {
    if (_wordAttempts.isEmpty) return "None";

    int maxAttempts = 0;
    int challengingWordIndex = 0;

    _wordAttempts.forEach((index, attempts) {
      if (attempts > maxAttempts) {
        maxAttempts = attempts;
        challengingWordIndex = index;
      }
    });

    if (challengingWordIndex < _wordList.length) {
      String word = _wordList[challengingWordIndex];
      // Trim long words to prevent overflow
      if (word.length > 12) {
        word = word.substring(0, 10) + "...";
      }
      return "$word ($maxAttempts attempts)";
    } else {
      return "None";
    }
  }

  // Helper widget for rule points
  Widget _buildRulePoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple)),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 16, height: 1.3))),
        ],
      ),
    );
  }

  // Helper method to build cloud shapes
  Widget _buildCloud(double size) {
    return Container(
      width: size,
      height: size * 0.6,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(size / 2),
      ),
    );
  }

  // Add music toggle button to the UI
  Widget _buildMusicToggleButton() {
    return IconButton(
      icon: Icon(
        _isMusicEnabled ? Icons.music_note : Icons.music_off,
        color: _isMusicEnabled ? Colors.purple : Colors.grey,
      ),
      onPressed: () {
        setState(() {
          _isMusicEnabled = !_isMusicEnabled;
          _audioPlayerService.setMusicEnabled(_isMusicEnabled);
        });
      },
      tooltip: _isMusicEnabled ? 'Disable Music' : 'Enable Music',
    );
  }
}

class RoadPainter extends CustomPainter {
  final int wordCount;
  final int currentIndex;

  RoadPainter({
    required this.wordCount,
    required this.currentIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double roadWidth = size.width;
    final double roadHeight = 10.0;
    final double roadY = size.height / 2;

    // Paint for the road background
    final roadPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadHeight
      ..strokeCap = StrokeCap.round;

    // Paint for the completed road
    final completedRoadPaint = Paint()
      ..color = Colors.green.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = roadHeight
      ..strokeCap = StrokeCap.round;

    // Draw the main road line
    canvas.drawLine(
      Offset(0, roadY),
      Offset(roadWidth, roadY),
      roadPaint,
    );

    // Calculate word position spacing
    final wordSpacing = roadWidth / (wordCount + 1);

    // Draw the road completion based on current index
    if (currentIndex > 0) {
      final completedWidth = wordSpacing * (currentIndex + 1);
      canvas.drawLine(
        Offset(0, roadY),
        Offset(completedWidth, roadY),
        completedRoadPaint,
      );
    }

    // Draw dashes on the road
    final dashPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int i = 0; i < wordCount; i++) {
      final x = wordSpacing * (i + 1);
      canvas.drawLine(
        Offset(x - 10, roadY),
        Offset(x + 10, roadY),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(RoadPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.wordCount != wordCount;
  }
}

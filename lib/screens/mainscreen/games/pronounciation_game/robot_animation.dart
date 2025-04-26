import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Controller for robot animations in the pronunciation game
class RobotAnimationController {
  final AnimationController controller;
  final double jumpHeight;
  final Curve jumpCurve;
  final double horizontalDistance;

  Animation<double>? _heightAnimation;
  Animation<double>? _horizontalAnimation;
  String _currentState = 'idle';
  String _previousState = 'idle';
  double _transitionProgress = 1.0;

  // Track additional animation states
  bool _isJumpingSuccess = false;
  bool _isJumpingFail = false;
  bool _isReturning = false;
  double _horizontalOffset = 0;

  // Animation phases for sequences
  int _animationPhase = 0;
  bool _inSequence = false;

  // Image paths
  static const String idleRobotPath = 'assets/robots/idle_robot.png';
  static const String jumpingRobotPath = 'assets/robots/jumping_robot.png';
  static const String happyRobotPath = 'assets/robots/happy_robot.png';
  static const String angryRobotPath = 'assets/robots/angry_robot.png';

  RobotAnimationController({
    required this.controller,
    this.jumpHeight = 50.0,
    this.jumpCurve = Curves.easeOutQuad,
    this.horizontalDistance = 60.0,
  }) {
    _initializeAnimations();
  }

  void _initializeAnimations() {
    // Initialize the height animation for jumping
    _heightAnimation = Tween<double>(
      begin: 0.0,
      end: jumpHeight,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: jumpCurve,
      ),
    );

    // Initialize horizontal movement
    _horizontalAnimation = Tween<double>(
      begin: 0.0,
      end: horizontalDistance,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: jumpCurve,
      ),
    );
  }

  /// Start a jump success animation sequence
  void startJumpSuccessAnimation() {
    if (controller.isAnimating) {
      controller.stop();
    }

    _inSequence = true;
    _animationPhase = 0;
    _isJumpingSuccess = true;
    _isJumpingFail = false;
    _isReturning = false;
    _horizontalOffset = 0;
    _previousState = _currentState;
    _currentState = 'jumping';
    _transitionProgress = 0.0;

    // Start the first phase - jump
    controller.reset();
    controller.duration = const Duration(milliseconds: 1500);
    controller.forward().then((_) {
      // Move to phase 2 - emotion (happy)
      _animationPhase = 1;
      _currentState = 'happy';
      _transitionProgress = 0.0;

      // After a delay, return to idle
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!_inSequence) return; // Safety check

        _animationPhase = 2;
        _currentState = 'idle';
        _transitionProgress = 0.0;
        _isJumpingSuccess = false;
        _inSequence = false;
      });
    });
  }

  /// Start a jump fail animation sequence
  void startJumpFailAnimation() {
    if (controller.isAnimating) {
      controller.stop();
    }

    _inSequence = true;
    _animationPhase = 0;
    _isJumpingFail = true;
    _isJumpingSuccess = false;
    _isReturning = false;
    _horizontalOffset = 0;
    _previousState = _currentState;
    _currentState = 'jumping';
    _transitionProgress = 0.0;

    // First phase - jump forward to obstacle (similar to success but lower)
    controller.reset();
    controller.duration = const Duration(milliseconds: 1500);
    controller.forward().then((_) {
      // Phase 2 - show angry state for 1 full second
      _animationPhase = 1;
      _currentState = 'angry';
      _transitionProgress = 0.0;
      _isJumpingFail = false;
      _isReturning = false;

      // After exactly 1 second, return to idle
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!_inSequence) return; // Safety check

        _animationPhase = 2;
        _currentState = 'idle';
        _transitionProgress = 0.0;
        _inSequence = false;
      });
    });
  }

  /// Start a simple jumping animation (legacy method)
  void startJumpingAction() {
    if (controller.isAnimating) {
      controller.stop();
    }

    _previousState = _currentState;
    _currentState = 'jumping';
    _transitionProgress = 0.0;
    controller.reset();
    controller.duration = const Duration(milliseconds: 800);
    controller.forward();
  }

  /// Change robot state with a smooth transition
  void changeState(String newState) {
    if (_currentState != newState) {
      _previousState = _currentState;
      _currentState = newState;
      _transitionProgress = 0.0;
      controller.reset();
      controller.forward();
    }
  }

  /// Set happy state
  void setHappyState() {
    changeState('happy');
  }

  /// Set angry state
  void setAngryState() {
    changeState('angry');
  }

  /// Reset to idle state
  void resetToIdle() {
    changeState('idle');
  }

  /// Get the current transition progress for image crossfade
  double getTransitionProgress() {
    // Map the animation controller value to transition progress
    if (_currentState == 'jumping') {
      // Make transition faster for jumping state
      return controller.value < 0.2 ? controller.value * 5 : 1.0;
    }
    return controller.value;
  }

  /// Get the current robot image path based on animation state
  String getCurrentRobotImage() {
    if (_currentState == 'jumping') {
      // When jumping is more than halfway done, show the jumping robot
      if (controller.value > 0.2 && controller.value < 0.8) {
        return jumpingRobotPath;
      } else {
        return idleRobotPath;
      }
    } else if (_currentState == 'happy') {
      return happyRobotPath;
    } else if (_currentState == 'angry') {
      return angryRobotPath;
    } else {
      return idleRobotPath;
    }
  }

  /// Get the previous robot image for crossfade effects
  String getPreviousRobotImage() {
    if (_previousState == 'jumping') {
      return jumpingRobotPath;
    } else if (_previousState == 'happy') {
      return happyRobotPath;
    } else if (_previousState == 'angry') {
      return angryRobotPath;
    } else {
      return idleRobotPath;
    }
  }

  /// Get the current vertical offset for jumping animations
  double getCurrentJumpOffset() {
    if (_heightAnimation == null || controller.value == 0) {
      return 0.0;
    }

    double jumpProgress = controller.value;

    // Create a parabolic arc for the jump
    // This simulates gravity by slowing down at the peak and accelerating back down
    double verticalOffset = 0.0;

    if (_animationPhase == 0) {
      // Use the sinusoidal formula to create a jump arc
      final parabolaValue = Math.sin(Math.pi * jumpProgress);

      if (_isJumpingFail) {
        // For failed jumps, make the arc 30px lower than success jumps
        verticalOffset = -(_heightAnimation!.value - 30) * parabolaValue;
      } else {
        verticalOffset = -_heightAnimation!.value * parabolaValue;
      }
    }

    return verticalOffset;
  }

  /// Get the current horizontal offset for animations
  double getCurrentHorizontalOffset() {
    if (_horizontalAnimation == null || controller.value == 0) {
      return 0.0;
    }

    double progress = controller.value;

    if (_isJumpingFail) {
      // For failed jumps, use same horizontal movement as success
      return _horizontalAnimation!.value * progress;
    } else if (_isJumpingSuccess) {
      // Success jump - full horizontal movement
      return _horizontalAnimation!.value * progress;
    }

    // Normal jump - just go up and down without horizontal movement
    return 0.0;
  }
}

/// Controller class for animating the robot
class AnimatedRobotController {
  _AnimatedRobotState? _state;

  // Jump configuration
  double _jumpHeight = 50.0;
  double _horizontalDistance = 0.0;
  Duration _jumpDuration = const Duration(milliseconds: 800);
  Curve _jumpCurve = Curves.easeOutQuart;

  // Connect to robot widget state
  void _connect(_AnimatedRobotState state) {
    _state = state;
  }

  // Disconnect from robot widget state
  void _disconnect(_AnimatedRobotState state) {
    if (_state == state) {
      _state = null;
    }
  }

  /// Configure jump parameters
  void configureJump(
      {double? height,
      double? horizontalDistance,
      Duration? duration,
      Curve? curve}) {
    if (height != null) _jumpHeight = height;
    if (horizontalDistance != null) _horizontalDistance = horizontalDistance;
    if (duration != null) _jumpDuration = duration;
    if (curve != null) _jumpCurve = curve;

    // Update the state if connected
    _state?.updateJumpParameters(
        _jumpHeight, _horizontalDistance, _jumpDuration, _jumpCurve);
  }

  // Start a standard jump animation
  void jumpRobot() {
    _state?.jumpingAction();
  }

  // Start jump + success animation sequence
  void jumpSuccessAnimation() {
    _state?.jumpSuccessAnimation();
  }

  // Start jump + fail animation sequence
  void jumpFailAnimation() {
    _state?.jumpFailAnimation();
  }

  void setHappy() {
    _state?.setHappyState();
  }

  void setAngry() {
    _state?.setAngryState();
  }

  void resetToIdle() {
    _state?.resetToIdle();
  }
}

/// Widget to display an animated robot
class AnimatedRobot extends StatefulWidget {
  final double size;
  final double jumpHeight;
  final Duration transitionDuration;

  // Direct controller reference for external use
  final AnimatedRobotController? controller;

  const AnimatedRobot({
    Key? key,
    required this.size,
    this.jumpHeight = 50.0,
    this.transitionDuration = const Duration(milliseconds: 800),
    this.controller,
  }) : super(key: key);

  @override
  State<AnimatedRobot> createState() => _AnimatedRobotState();
}

class _AnimatedRobotState extends State<AnimatedRobot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late RobotAnimationController _robotController;

  // Current jump parameters
  double _currentJumpHeight = 50.0;
  double _currentHorizontalDistance = 0.0;
  Duration _currentJumpDuration = const Duration(milliseconds: 800);
  Curve _currentJumpCurve = Curves.easeOutQuart;

  @override
  void initState() {
    super.initState();

    // Set initial jump height from widget
    _currentJumpHeight = widget.jumpHeight;
    _currentJumpDuration = widget.transitionDuration;

    // Create an animation controller with configurable duration
    _controller = AnimationController(
      vsync: this,
      duration: _currentJumpDuration,
    );

    // Add a status listener to handle animation completion
    _controller.addStatusListener(_handleAnimationStatus);

    // Create the robot animation controller
    _robotController = RobotAnimationController(
      controller: _controller,
      jumpHeight: _currentJumpHeight,
      jumpCurve: _currentJumpCurve,
      horizontalDistance: _currentHorizontalDistance,
    );

    // Connect to the controller if it exists
    if (widget.controller != null) {
      widget.controller!._connect(this);
    }
  }

  // Update jump parameters
  void updateJumpParameters(double jumpHeight, double horizontalDistance,
      Duration duration, Curve curve) {
    setState(() {
      _currentJumpHeight = jumpHeight;
      _currentHorizontalDistance = horizontalDistance;
      _currentJumpDuration = duration;
      _currentJumpCurve = curve;

      // Update controller duration
      _controller.duration = duration;

      // Update robot controller
      _robotController = RobotAnimationController(
        controller: _controller,
        jumpHeight: jumpHeight,
        jumpCurve: curve,
        horizontalDistance: horizontalDistance,
      );
    });
  }

  @override
  void dispose() {
    // Disconnect from the controller if it exists
    if (widget.controller != null) {
      widget.controller!._disconnect(this);
    }

    _controller.removeStatusListener(_handleAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() {});
    }
  }

  // Standard jump animation
  void jumpingAction() {
    _robotController.startJumpingAction();
    setState(() {});
  }

  // Jump success animation sequence
  void jumpSuccessAnimation() {
    _robotController.startJumpSuccessAnimation();
    setState(() {});
  }

  // Jump failure animation sequence
  void jumpFailAnimation() {
    _robotController.startJumpFailAnimation();
    setState(() {});
  }

  // Set happy state
  void setHappyState() {
    _robotController.setHappyState();
    setState(() {});
  }

  // Set angry state
  void setAngryState() {
    _robotController.setAngryState();
    setState(() {});
  }

  // Reset to idle state
  void resetToIdle() {
    _robotController.resetToIdle();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final currentImage = _robotController.getCurrentRobotImage();
        final previousImage = _robotController.getPreviousRobotImage();
        final transitionProgress = _robotController.getTransitionProgress();

        // Get both vertical and horizontal offsets
        final verticalOffset = _robotController.getCurrentJumpOffset();
        final horizontalOffset = _robotController.getCurrentHorizontalOffset();

        return GestureDetector(
          onTap: () {
            jumpingAction();
          },
          child: Transform.translate(
            offset: Offset(horizontalOffset, verticalOffset),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Previous image fading out
                if (transitionProgress < 1.0)
                  Opacity(
                    opacity: 1.0 - transitionProgress,
                    child: Image.asset(
                      previousImage,
                      width: widget.size,
                      height: widget.size,
                    ),
                  ),
                // Current image fading in
                Opacity(
                  opacity: transitionProgress,
                  child: Image.asset(
                    currentImage,
                    width: widget.size,
                    height: widget.size,
                    errorBuilder: (context, error, stackTrace) {
                      print('Error loading robot image: $error');
                      return Container(
                        width: widget.size,
                        height: widget.size,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text(
                            'Error Loading Robot',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Math utility class for animation calculations
class Math {
  static double sin(double radians) {
    return math.sin(radians);
  }

  static double pi = 3.14159265359;
}

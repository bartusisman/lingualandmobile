import 'dart:async';
import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'components/bird.dart';
import 'components/hole.dart';
import 'components/background.dart';

class FlappyGameWorld extends FlameGame with TapDetector {
  static const int kMaxHoles = 5;
  static const double kBounceInterval = 1.0; // Shorter bounce interval
  static const int kInitialDelayInSeconds = 1;
  static const double kFixedGapY = 0.5;

  // Game components
  GameBackground? background;
  Bird? bird;
  Hole? currentHole;

  // Game state variables
  bool _isPassing = false;
  bool _isGameStarted = false;
  bool _isCollisionDetectionEnabled = true;
  int _holesPassed = 0;
  double _timeSinceLastBounce = 0;
  bool _isProcessingCollision = false;
  double _collisionCooldown = 0;

  // Callbacks for the game launcher
  final Function(bool)? onStateChanged;
  final Function(int)? onHoleCompleted;
  final Function()? onGameComplete;

  // Constructor
  FlappyGameWorld({
    this.onStateChanged,
    this.onHoleCompleted,
    this.onGameComplete,
  });

  // Total number of holes to complete the game
  int get totalHoles => kMaxHoles;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Add background
    background = GameBackground();
    add(background!);

    // Add bird
    bird = Bird();
    bird!.position = Vector2(size.x * 0.3, size.y * 0.5);
    bird!.size = Vector2(80, 80); // Adjusted for robot sprite
    add(bird!);

    // Start the game after a short delay
    Future.delayed(Duration(seconds: kInitialDelayInSeconds), () {
      _isGameStarted = true;
      _addCurrentHole();

      // Add a visual cue
      _addVisualCue();
    });

    return;
  }

  void _addCurrentHole() {
    if (_holesPassed >= kMaxHoles) {
      // Game completed
      onGameComplete?.call();
      return;
    }

    // Position the hole closer to the bird
    double holeX = size.x * 0.6;
    double holeY = size.y * kFixedGapY;

    // Create the hole
    currentHole = Hole(
      position: Vector2(holeX, holeY),
      size: Vector2(120, 120),
      gapSize: 160,
      onBirdCollision: null, // We'll handle collisions directly
    );

    currentHole!.opacity = 1.0;
    add(currentHole!);
  }

  void _moveHole() {
    // Simple movement with no effects
    currentHole?.add(
      MoveByEffect(
        Vector2(-size.x * 1.5, 0),
        EffectController(duration: 1.5, curve: Curves.linear),
        onComplete: () {
          _onHoleOffScreen();
        },
      ),
    );
  }

  void _onHoleOffScreen() {
    // Remove the current hole
    currentHole?.removeFromParent();
    currentHole = null;

    // Add the next hole if we haven't reached the limit
    if (_holesPassed < kMaxHoles) {
      Future.delayed(Duration(milliseconds: 300), () {
        if (this.isMounted) {
          _addCurrentHole();
        }
      });
    } else {
      // Game completed
      onGameComplete?.call();
    }
  }

  void togglePassingState(bool isPassing) {
    if (_isPassing != isPassing) {
      _isPassing = isPassing;
      onStateChanged?.call(_isPassing);

      // If passing is enabled, let the bird pass through
      if (_isPassing && currentHole != null && !bird!.isColliding) {
        _passThroughHole();
      }
    }
  }

  void _passThroughHole() {
    if (currentHole == null || bird == null || bird!.isColliding) return;

    // Mark the hole as passed
    currentHole!.markAsPassed();

    // Make the bird pass through
    bird!.setPassingEnabled(true);
    bird!.passHole(targetY: currentHole!.position.y);

    // Increment the holes passed
    _holesPassed++;
    onHoleCompleted?.call(_holesPassed);

    // Disable collision detection temporarily
    _isCollisionDetectionEnabled = false;

    // Move the hole after a short delay
    Future.delayed(Duration(milliseconds: 400), () {
      _moveHole();

      // Re-enable collision detection
      Future.delayed(Duration(milliseconds: 600), () {
        _isCollisionDetectionEnabled = true;

        // Reset passing state
        _isPassing = false;
        onStateChanged?.call(_isPassing);
        bird!.setPassingEnabled(false);
      });
    });
  }

  @override
  void onTap() {
    // For testing - toggle passing state on tap
    if (_isGameStarted && !bird!.isColliding) {
      togglePassingState(!_isPassing);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!_isGameStarted) return;

    // Update bounce timer
    _timeSinceLastBounce += dt;

    // If processing a collision, update cooldown
    if (_isProcessingCollision) {
      _collisionCooldown -= dt;
      if (_collisionCooldown <= 0) {
        _isProcessingCollision = false;
      }
      return; // Skip collision detection during animation
    }

    // Handle collision and bouncing
    if (_isCollisionDetectionEnabled &&
        bird != null &&
        currentHole != null &&
        !bird!.isColliding &&
        !_isPassing) {
      // Check if it's time to bounce
      if (_timeSinceLastBounce >= kBounceInterval) {
        _timeSinceLastBounce = 0;

        // Trigger the robot's bounce back and animation sequence
        bird!.bounceBack();

        // Set a cooldown to prevent multiple collisions during animation
        _isProcessingCollision = true;
        _collisionCooldown = 2.4; // Full animation cycle time
      }
    }
  }

  void processCorrectPronunciation() {
    // If the game has started and the bird is not in a collision state
    if (_isGameStarted && bird != null && !bird!.isColliding) {
      // Set passing state to true
      togglePassingState(true);
    }
  }

  void _addVisualCue() {
    // Add a simple arrow pointing to the gap
    final arrowComponent = TextComponent(
      text: '→',
      textRenderer: TextPaint(
        style: TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2(size.x * 0.45, size.y * 0.5),
      anchor: Anchor.center,
    );

    add(arrowComponent);

    // Remove the arrow after 5 seconds
    Future.delayed(Duration(seconds: 5), () {
      if (arrowComponent.parent != null) {
        arrowComponent.removeFromParent();
      }
    });
  }
}

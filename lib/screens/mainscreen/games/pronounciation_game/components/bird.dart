import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class Bird extends PositionComponent with HasGameRef {
  final Vector2 initialPosition = Vector2(200, 300);
  Vector2 originalPosition = Vector2.zero();
  final Vector2 velocity = Vector2(0, 0);
  final double bounceDistance = 50.0;
  bool isMoving = false;
  bool isColliding = false;
  bool isPassingEnabled = false;

  // Robot animation states
  late SpriteComponent _robotSprite;
  late Sprite _idleRobotSprite;
  late Sprite _jumpingRobotSprite;
  late Sprite _angryRobotSprite;
  late Sprite _happyRobotSprite;
  RobotState _currentState = RobotState.idle;

  // Animation timing
  double _stateTimer = 0.0;
  double _animDelay = 0.8; // Animation transition delay in seconds

  // Collision hitbox
  late CircleHitbox hitbox;

  Bird() : super(size: Vector2(80, 80));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    position = initialPosition;
    originalPosition = Vector2(position.x, position.y);

    try {
      // Load robot sprites
      print("🤖 Attempting to load robot sprites...");
      _idleRobotSprite =
          await gameRef.loadSprite('robot_actions/idle_robot.png');
      print("✅ Loaded idle_robot.png");

      _jumpingRobotSprite =
          await gameRef.loadSprite('robot_actions/jumping_robot.png');
      print("✅ Loaded jumping_robot.png");

      _angryRobotSprite =
          await gameRef.loadSprite('robot_actions/angry_robot.png');
      print("✅ Loaded angry_robot.png");

      _happyRobotSprite =
          await gameRef.loadSprite('robot_actions/happy_robot.png');
      print("✅ Loaded happy_robot.png");

      // Create robot sprite component
      _robotSprite = SpriteComponent(
        sprite: _idleRobotSprite,
        size: size,
        anchor: Anchor.center,
        position: size / 2,
      );
      add(_robotSprite);
      print("🤖 Robot sprite added to the game!");
    } catch (e) {
      print("❌ Error loading robot sprites: $e");
      // Use a fallback colored rectangle if sprites fail to load
      final defaultComponent = RectangleComponent(
        size: size,
        paint: Paint()..color = Colors.blue,
        anchor: Anchor.center,
        position: size / 2,
      );
      add(defaultComponent);
      print("🔵 Using fallback colored rectangle instead");
    }

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: size.x * 0.3,
      position: Vector2(size.x * 0.5, size.y * 0.5),
      anchor: Anchor.center,
    );
    add(hitbox);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update animation state timer
    _stateTimer += dt;

    // Handle state transitions based on timer
    _updateRobotState(dt);

    // Ensure the bird stays within the visible game area
    if (position.x < 0) {
      position.x = 0;
    }

    // If the bird is in a collision state, ensure it doesn't move forward
    if (isColliding) {
      // Prevent any forward movement during collision
      if (position.x > originalPosition.x) {
        position.x = originalPosition.x;
      }
    }
  }

  void _updateRobotState(double dt) {
    // Handle state transitions for crash flow
    if (isColliding && !isPassingEnabled) {
      switch (_currentState) {
        case RobotState.idle:
          _changeState(RobotState.jumping);
          break;
        case RobotState.jumping:
          if (_stateTimer >= _animDelay) {
            _changeState(RobotState.angry);
          }
          break;
        case RobotState.angry:
          if (_stateTimer >= _animDelay) {
            _changeState(RobotState.idle);
          }
          break;
        default:
          break;
      }
    }
    // Handle state transitions for pass flow
    else if (isPassingEnabled) {
      switch (_currentState) {
        case RobotState.idle:
          _changeState(RobotState.jumping);
          break;
        case RobotState.jumping:
          if (_stateTimer >= _animDelay) {
            _changeState(RobotState.happy);
          }
          break;
        case RobotState.happy:
          if (_stateTimer >= _animDelay) {
            _changeState(RobotState.idle);
          }
          break;
        default:
          break;
      }
    }
    // Return to idle if no special condition
    else if (_currentState != RobotState.idle && _stateTimer >= _animDelay) {
      _changeState(RobotState.idle);
    }
  }

  void _changeState(RobotState newState) {
    if (_currentState == newState) return;
    _currentState = newState;
    _stateTimer = 0;

    // Update sprite based on state
    switch (newState) {
      case RobotState.idle:
        _robotSprite.sprite = _idleRobotSprite;
        break;
      case RobotState.jumping:
        _robotSprite.sprite = _jumpingRobotSprite;
        break;
      case RobotState.angry:
        _robotSprite.sprite = _angryRobotSprite;
        break;
      case RobotState.happy:
        _robotSprite.sprite = _happyRobotSprite;
        break;
    }
  }

  // Get the bird's collision bounds
  Rect getCollisionBounds() {
    return Rect.fromCenter(
      center: Offset(position.x, position.y),
      width: size.x * 0.6,
      height: size.y * 0.6,
    );
  }

  void bounceBack() {
    // Only bounce if not already in a collision state
    if (isColliding) return;

    // Remove any existing effects first
    removeAll(children.whereType<Effect>());

    // Set collision state
    isColliding = true;

    // Change state to jumping (start of crash sequence)
    _changeState(RobotState.jumping);

    // Simple bounce animation - move back and return
    add(
      SequenceEffect([
        // Quick bounce back
        MoveByEffect(
          Vector2(-40, 0),
          EffectController(duration: 0.3, curve: Curves.easeOut),
        ),
        // Return to position
        MoveByEffect(
          Vector2(20, 0),
          EffectController(duration: 0.3, curve: Curves.easeIn),
          onComplete: () {
            // State will continue to cycle through the crash flow
            // based on the timer in update()
          },
        ),
      ]),
    );

    // Small rotation for visual feedback
    add(
      SequenceEffect([
        RotateEffect.to(
          -0.1,
          EffectController(duration: 0.3),
        ),
        RotateEffect.to(
          0.0,
          EffectController(duration: 0.3),
          onComplete: () {
            // Reset collision state after the full bounce animation
            Future.delayed(Duration(milliseconds: 1600), () {
              if (this.isMounted) {
                isColliding = false;
              }
            });
          },
        ),
      ]),
    );
  }

  void passHole({required double targetY}) {
    // Only pass if passing is enabled
    if (!isPassingEnabled) {
      bounceBack();
      return;
    }

    // Remove any existing effects first
    removeAll(children.whereType<Effect>());

    // Set collision state to prevent other interactions
    isColliding = true;

    // Change state to jumping (start of pass sequence)
    _changeState(RobotState.jumping);

    // Store original position to return to later
    final originalPosition = position.clone();

    // Pass animation - move to gap and back
    add(
      SequenceEffect([
        // Move to the gap position
        MoveToEffect(
          Vector2(position.x + 60, targetY),
          EffectController(duration: 0.6, curve: Curves.easeOut),
          onComplete: () {
            // Change to happy state when reaching the hole
            _changeState(RobotState.happy);
          },
        ),
        // Continue past the pipe
        MoveByEffect(
          Vector2(30, 0),
          EffectController(duration: 0.4),
        ),
        // Return to original position
        MoveToEffect(
          originalPosition,
          EffectController(duration: 0.6, curve: Curves.easeOut),
          onComplete: () {
            // Reset states after animation completes
            Future.delayed(Duration(milliseconds: 800), () {
              if (this.isMounted) {
                isColliding = false;
                _changeState(RobotState.idle);
              }
            });
          },
        ),
      ]),
    );
  }

  // Set whether the bird can pass through holes
  void setPassingEnabled(bool enabled) {
    isPassingEnabled = enabled;
    if (enabled) {
      _changeState(RobotState.jumping);
    }
  }

  void _cancelOngoingAnimations() {
    // Remove all existing effects
    children.whereType<SequenceEffect>().toList().forEach((effect) {
      remove(effect);
    });
  }
}

// Robot animation states
enum RobotState { idle, jumping, angry, happy }

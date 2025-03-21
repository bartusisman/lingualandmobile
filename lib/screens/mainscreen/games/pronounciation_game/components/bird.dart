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
  bool fastFlapping = false;
  bool isColliding = false;
  bool isPassingEnabled = false;

  // Bird colors
  final Paint _bodyPaint = Paint()..color = Colors.amber;
  final Paint _wingPaint = Paint()..color = Colors.amber.shade600;
  final Paint _beakPaint = Paint()..color = Colors.orange;
  final Paint _eyePaint = Paint()..color = Colors.white;
  final Paint _pupilPaint = Paint()..color = Colors.black;

  // Animation values
  double _wingAngle = 0.0;
  double _floatOffset = 0.0;
  double _time = 0.0;

  // Collision hitbox
  late CircleHitbox hitbox;

  Bird() : super(size: Vector2(80, 60));

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    position = initialPosition;
    originalPosition = Vector2(position.x, position.y);

    // Add collision hitbox
    hitbox = CircleHitbox(
      radius: size.x * 0.3,
      position: Vector2(size.x * 0.4, size.y * 0.5),
      anchor: Anchor.center,
    );
    add(hitbox);

    // Add custom effect to animate the bird
    add(
      TimerComponent(
        period: 0.016, // Approximately 60fps
        repeat: true,
        onTick: () {
          _floatOffset = math.sin(_time * 3) * 8;
          _wingAngle = math.sin(_time * 8) * 0.3;
          _time += 0.016;
        },
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    // Update wing flapping speed based on state
    if (fastFlapping) {
      _wingAngle = math.sin(_time * 16) * 0.5; // Faster wing flapping
    } else {
      _wingAngle = math.sin(_time * 8) * 0.3; // Normal wing flapping
    }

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

  @override
  void render(Canvas canvas) {
    // Apply the float offset for a more natural hovering motion
    canvas.save();
    canvas.translate(0, _floatOffset);

    _renderBird(canvas);

    // Restore canvas state
    canvas.restore();

    super.render(canvas);
  }

  void _renderBird(Canvas canvas) {
    // Body (oval)
    final bodyRect = Rect.fromCenter(
      center: Offset(size.x * 0.4, size.y * 0.5),
      width: size.x * 0.7,
      height: size.y * 0.5,
    );
    canvas.drawOval(bodyRect, _bodyPaint);

    // Wing (save to apply rotation)
    canvas.save();
    final wingCenter = Offset(size.x * 0.35, size.y * 0.4);
    canvas.translate(wingCenter.dx, wingCenter.dy);
    canvas.rotate(_wingAngle);
    canvas.translate(-wingCenter.dx, -wingCenter.dy);

    final wingPath = Path()
      ..moveTo(size.x * 0.2, size.y * 0.3)
      ..lineTo(size.x * 0.1, size.y * 0.6)
      ..lineTo(size.x * 0.4, size.y * 0.6)
      ..lineTo(size.x * 0.5, size.y * 0.3)
      ..close();
    canvas.drawPath(wingPath, _wingPaint);
    canvas.restore();

    // Head (circle)
    canvas.drawCircle(
      Offset(size.x * 0.7, size.y * 0.4),
      size.x * 0.2,
      _bodyPaint,
    );

    // Beak (triangle)
    final beakPath = Path()
      ..moveTo(size.x * 0.85, size.y * 0.38)
      ..lineTo(size.x * 1.1, size.y * 0.35)
      ..lineTo(size.x * 0.85, size.y * 0.5)
      ..close();
    canvas.drawPath(beakPath, _beakPaint);

    // Eyes
    canvas.drawCircle(
      Offset(size.x * 0.75, size.y * 0.35),
      size.x * 0.08,
      _eyePaint,
    );

    canvas.drawCircle(
      Offset(size.x * 0.77, size.y * 0.35),
      size.x * 0.04,
      _pupilPaint,
    );

    // Tail feathers
    final tailPath = Path()
      ..moveTo(size.x * 0.1, size.y * 0.4)
      ..lineTo(size.x * 0.0, size.y * 0.3)
      ..lineTo(size.x * 0.15, size.y * 0.45)
      ..close();
    canvas.drawPath(tailPath, _wingPaint);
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

    // Fast wing flapping during bounce
    fastFlapping = true;

    // Simple bounce animation - just move back a bit and return
    add(
      SequenceEffect([
        // Quick bounce back
        MoveByEffect(
          Vector2(-40, 0),
          EffectController(duration: 0.2, curve: Curves.easeOut),
        ),
        // Return to position
        MoveByEffect(
          Vector2(20, 0),
          EffectController(duration: 0.2, curve: Curves.easeIn),
          onComplete: () {
            // Reset collision state after animation completes
            isColliding = false;
            fastFlapping = false;
          },
        ),
      ]),
    );

    // Simple rotation for visual feedback
    add(
      SequenceEffect([
        RotateEffect.to(
          -0.1,
          EffectController(duration: 0.2),
        ),
        RotateEffect.to(
          0.0,
          EffectController(duration: 0.2),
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

    // Fast wing flapping during flight
    fastFlapping = true;

    // Store original position to return to later
    final originalPosition = position.clone();

    // Simple passing animation - move to gap and back
    add(
      SequenceEffect([
        // Move to the gap position
        MoveToEffect(
          Vector2(position.x + 60, targetY),
          EffectController(duration: 0.3, curve: Curves.easeOut),
        ),
        // Continue past the pipe
        MoveByEffect(
          Vector2(30, 0),
          EffectController(duration: 0.2),
        ),
        // Return to original position
        MoveToEffect(
          originalPosition,
          EffectController(duration: 0.3, curve: Curves.easeOut),
          onComplete: () {
            // Reset states after animation completes
            isColliding = false;
            fastFlapping = false;
          },
        ),
      ]),
    );
  }

  // Set whether the bird can pass through holes
  void setPassingEnabled(bool enabled) {
    isPassingEnabled = enabled;
  }

  void _cancelOngoingAnimations() {
    // Remove all existing effects
    children.whereType<SequenceEffect>().toList().forEach((effect) {
      remove(effect);
      print('Removed existing animation');
    });

    // Also remove any timers for wing flapping
    children
        .whereType<TimerComponent>()
        .where((timer) => timer != children.first)
        .toList()
        .forEach((timer) {
      remove(timer);
    });
  }
}

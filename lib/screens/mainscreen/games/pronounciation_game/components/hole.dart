import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import 'bird.dart';

class Hole extends PositionComponent with HasGameRef {
  bool isPassed = false;
  // We'll manually handle opacity instead of using OpacityProvider
  double _opacity = 1.0;
  final Paint _normalPaint = Paint()..color = Colors.green.shade800;
  final Paint _passedPaint = Paint()..color = Colors.green.shade400;
  final Paint _borderPaint = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0;
  final Paint _capPaint = Paint()..color = Colors.green.shade900;

  // Gap size is the vertical space between the two pipes
  final double gapSize;
  late double _screenHeight;

  // Collision hitboxes
  late RectangleHitbox topPipeHitbox;
  late RectangleHitbox bottomPipeHitbox;

  // Callback for collision
  final Function(Bird)? onBirdCollision;

  // Flash animation control
  bool _isFlashing = false;
  double _flashOpacity = 0.0;

  // Getter and setter for opacity
  double get opacity => _opacity;
  set opacity(double value) {
    _opacity = value;
  }

  Hole({
    required Vector2 position,
    required Vector2 size,
    this.gapSize = 150.0,
    this.onBirdCollision,
  }) : super(position: position, size: size);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _screenHeight = gameRef.size.y;

    // Add collision hitboxes for the pipes
    // Top pipe hitbox
    final topHeight = position.y - (gapSize / 2);
    topPipeHitbox = RectangleHitbox(
      position: Vector2(0, -topHeight),
      size: Vector2(size.x, topHeight),
    );
    add(topPipeHitbox);

    // Bottom pipe hitbox
    final bottomStartY = gapSize / 2;
    final bottomHeight = _screenHeight - position.y - (gapSize / 2);
    bottomPipeHitbox = RectangleHitbox(
      position: Vector2(0, bottomStartY),
      size: Vector2(size.x, bottomHeight),
    );
    add(bottomPipeHitbox);
  }

  // Check if a point is within the gap
  bool isPointInGap(Vector2 point) {
    final localPoint = point - position;
    return localPoint.y >= -gapSize / 2 && localPoint.y <= gapSize / 2;
  }

  // Check if a bird is colliding with the pipes
  bool checkBirdCollision(Bird bird) {
    // If the bird is in passing mode, no collision
    if (bird.isPassingEnabled) {
      return false;
    }

    // Get the bird's collision bounds
    final birdBounds = bird.getCollisionBounds();

    // Get the pipe bounds
    final topPipeBounds =
        Rect.fromLTWH(position.x, 0, size.x, position.y - (gapSize / 2));

    final bottomPipeBounds = Rect.fromLTWH(
        position.x,
        position.y + (gapSize / 2),
        size.x,
        _screenHeight - position.y - (gapSize / 2));

    // Check for intersection with either pipe
    if (birdBounds.overlaps(topPipeBounds) ||
        birdBounds.overlaps(bottomPipeBounds)) {
      // Bird is colliding with the pipe
      print("HOLE: Bird collision detected with pipe!");

      // Call the collision callback if provided
      onBirdCollision?.call(bird);

      return true;
    }

    return false;
  }

  @override
  void render(Canvas canvas) {
    final paint = isPassed ? _passedPaint : _normalPaint;

    // Apply opacity to all paints
    final opacityPaint = Paint()..color = paint.color.withOpacity(_opacity);
    final opacityBorderPaint = Paint()
      ..color = _borderPaint.color.withOpacity(_opacity)
      ..style = _borderPaint.style
      ..strokeWidth = _borderPaint.strokeWidth;
    final opacityCapPaint = Paint()
      ..color = _capPaint.color.withOpacity(_opacity);

    // Draw top pipe - from top of screen to top of gap
    final topHeight = position.y - (gapSize / 2);
    final topRect = Rect.fromLTWH(0, -topHeight, size.x, topHeight);
    canvas.drawRect(topRect, opacityPaint);

    // Draw pipe cap for top pipe (make it more pronounced)
    final topCapRect = Rect.fromLTWH(-15, -gapSize / 2 - 20, size.x + 30, 20);
    canvas.drawRect(topCapRect, opacityCapPaint);

    // Draw bottom pipe - from bottom of gap to bottom of screen
    final bottomStartY = gapSize / 2;
    final bottomHeight = _screenHeight - position.y - (gapSize / 2);
    final bottomRect = Rect.fromLTWH(0, bottomStartY, size.x, bottomHeight);
    canvas.drawRect(bottomRect, opacityPaint);

    // Draw pipe cap for bottom pipe (make it more pronounced)
    final bottomCapRect = Rect.fromLTWH(-15, gapSize / 2, size.x + 30, 20);
    canvas.drawRect(bottomCapRect, opacityCapPaint);

    // Draw borders for pipes
    canvas.drawRect(topRect, opacityBorderPaint);
    canvas.drawRect(bottomRect, opacityBorderPaint);
    canvas.drawRect(topCapRect, opacityBorderPaint);
    canvas.drawRect(bottomCapRect, opacityBorderPaint);

    // Draw gap indicator - more visible now
    final gapRect = Rect.fromLTWH(-5, -gapSize / 2, 10, gapSize);
    if (!isPassed) {
      // Red indicator for non-passed holes
      canvas.drawRect(
        gapRect,
        Paint()
          ..color = Colors.red.withOpacity(0.4 * _opacity)
          ..style = PaintingStyle.fill,
      );

      // Add a subtle "target" appearance to the gap
      canvas.drawRect(
        Rect.fromLTWH(-5, -gapSize / 2, 10, gapSize),
        Paint()
          ..color = Colors.white.withOpacity(_opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    } else {
      // Green indicator for passed holes
      canvas.drawRect(
        gapRect,
        Paint()
          ..color = Colors.green.withOpacity(0.4 * _opacity)
          ..style = PaintingStyle.fill,
      );

      // Success indication
      canvas.drawRect(
        Rect.fromLTWH(-5, -gapSize / 2, 10, gapSize),
        Paint()
          ..color = Colors.white.withOpacity(_opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Flash animation when passed
    if (_isFlashing && isPassed) {
      final flashPaint = Paint()
        ..color = Colors.white.withOpacity(_flashOpacity * _opacity);
      canvas.drawRect(topRect, flashPaint);
      canvas.drawRect(bottomRect, flashPaint);
      canvas.drawRect(topCapRect, flashPaint);
      canvas.drawRect(bottomCapRect, flashPaint);
    }

    super.render(canvas);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Update flash animation
    if (_isFlashing) {
      _flashOpacity -= dt * 2.0;
      if (_flashOpacity <= 0) {
        _isFlashing = false;
        _flashOpacity = 0;
      }
    }
  }

  void markAsPassed() {
    isPassed = true;

    // Simple visual feedback - just a flash
    _isFlashing = true;
    _flashOpacity = 1.0;
  }
}

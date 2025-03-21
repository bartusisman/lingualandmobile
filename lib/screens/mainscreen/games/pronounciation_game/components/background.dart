import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class GameBackground extends PositionComponent with HasGameRef {
  final Paint _skyPaint = Paint()..color = const Color(0xFF87CEEB);
  final Paint _cloudPaint = Paint()..color = Colors.white.withOpacity(0.9);
  final Paint _grassPaint = Paint()..color = const Color(0xFF4CAF50);
  final Paint _hillPaint = Paint()..color = const Color(0xFF8BC34A);
  final Paint _sunPaint = Paint()..color = const Color(0xFFFFC107);

  final List<Offset> _cloudPositions = [];
  final List<double> _cloudSizes = [];
  final Random _random = Random();

  GameBackground();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = gameRef.size;

    // Generate some random clouds
    final numClouds = 5 + _random.nextInt(3);

    for (int i = 0; i < numClouds; i++) {
      _cloudPositions.add(
        Offset(
          _random.nextDouble() * size.x,
          50 + _random.nextDouble() * 150,
        ),
      );

      _cloudSizes.add(50 + _random.nextDouble() * 50);
    }
  }

  @override
  void render(Canvas canvas) {
    _drawSky(canvas);
    _drawSun(canvas);
    _drawClouds(canvas);
    _drawHills(canvas);
    _drawGround(canvas);

    super.render(canvas);
  }

  void _drawSky(Canvas canvas) {
    final skyRect = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRect(skyRect, _skyPaint);
  }

  void _drawSun(Canvas canvas) {
    canvas.drawCircle(
      Offset(size.x * 0.8, size.y * 0.2),
      50,
      _sunPaint,
    );
  }

  void _drawClouds(Canvas canvas) {
    for (int i = 0; i < _cloudPositions.length; i++) {
      final position = _cloudPositions[i];
      final cloudSize = _cloudSizes[i];

      // Draw a fluffy cloud (multiple circles)
      canvas.drawCircle(
        position,
        cloudSize * 0.5,
        _cloudPaint,
      );

      canvas.drawCircle(
        Offset(position.dx + cloudSize * 0.3, position.dy - cloudSize * 0.1),
        cloudSize * 0.4,
        _cloudPaint,
      );

      canvas.drawCircle(
        Offset(position.dx - cloudSize * 0.2, position.dy),
        cloudSize * 0.4,
        _cloudPaint,
      );

      canvas.drawCircle(
        Offset(position.dx + cloudSize * 0.1, position.dy + cloudSize * 0.1),
        cloudSize * 0.3,
        _cloudPaint,
      );
    }
  }

  void _drawHills(Canvas canvas) {
    final path = Path();

    // Start at bottom left
    path.moveTo(0, size.y);

    // Create a series of hills
    double x = 0;
    final hillWidth = size.x / 6;

    while (x < size.x) {
      final hillHeight = 80 + _random.nextDouble() * 60;

      path.quadraticBezierTo(
        x + hillWidth / 2,
        size.y - hillHeight,
        x + hillWidth,
        size.y,
      );

      x += hillWidth;
    }

    // Close the path
    path.lineTo(size.x, size.y);
    path.close();

    canvas.drawPath(path, _hillPaint);
  }

  void _drawGround(Canvas canvas) {
    final groundRect = Rect.fromLTWH(
      0,
      size.y - 50,
      size.x,
      50,
    );

    canvas.drawRect(groundRect, _grassPaint);
  }
}

class Random {
  final math.Random _random = math.Random();

  double nextDouble() {
    return _random.nextDouble();
  }

  int nextInt(int max) {
    return _random.nextInt(max);
  }
}

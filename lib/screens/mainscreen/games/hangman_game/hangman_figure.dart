import 'package:flutter/material.dart';

class HangmanFigure extends StatelessWidget {
  final int incorrectGuesses;
  final double size;

  const HangmanFigure({
    super.key,
    required this.incorrectGuesses,
    this.size = 150.0, // Default size
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HangmanPainter(incorrectGuesses),
      ),
    );
  }
}

class _HangmanPainter extends CustomPainter {
  final int incorrectGuesses;

  _HangmanPainter(this.incorrectGuesses);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.brown // Child-friendly color for the gallows
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final bodyPaint = Paint()
      ..color = Colors.blueGrey // Color for the figure
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double w = size.width;
    final double h = size.height;

    // Base
    canvas.drawLine(
        Offset(w * 0.1, h * 0.95), Offset(w * 0.9, h * 0.95), paint);

    // Vertical pole
    canvas.drawLine(
        Offset(w * 0.25, h * 0.95), Offset(w * 0.25, h * 0.05), paint);

    // Horizontal beam
    canvas.drawLine(
        Offset(w * 0.25, h * 0.05), Offset(w * 0.7, h * 0.05), paint);

    // Rope
    canvas.drawLine(
        Offset(w * 0.65, h * 0.05), Offset(w * 0.65, h * 0.2), paint);

    // Head
    if (incorrectGuesses >= 1) {
      canvas.drawCircle(Offset(w * 0.65, h * 0.3), h * 0.1, bodyPaint);
    }

    // Body
    if (incorrectGuesses >= 2) {
      canvas.drawLine(
          Offset(w * 0.65, h * 0.4), Offset(w * 0.65, h * 0.65), bodyPaint);
    }

    // Left Arm
    if (incorrectGuesses >= 3) {
      canvas.drawLine(
          Offset(w * 0.65, h * 0.45), Offset(w * 0.5, h * 0.55), bodyPaint);
    }

    // Right Arm
    if (incorrectGuesses >= 4) {
      canvas.drawLine(
          Offset(w * 0.65, h * 0.45), Offset(w * 0.8, h * 0.55), bodyPaint);
    }

    // Left Leg
    if (incorrectGuesses >= 5) {
      canvas.drawLine(
          Offset(w * 0.65, h * 0.65), Offset(w * 0.55, h * 0.8), bodyPaint);
    }

    // Right Leg
    if (incorrectGuesses >= 6) {
      canvas.drawLine(
          Offset(w * 0.65, h * 0.65), Offset(w * 0.75, h * 0.8), bodyPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Repaint whenever incorrectGuesses changes
  }
}

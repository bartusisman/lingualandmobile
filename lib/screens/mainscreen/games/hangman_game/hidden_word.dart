import 'package:flutter/material.dart';

class HiddenWord extends StatelessWidget {
  final String word;
  final Set<String> guessedLetters;

  const HiddenWord({
    super.key,
    required this.word,
    required this.guessedLetters,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate potential max width for each letter container
    // This is an estimate, adjust as needed based on screen size/layout
    double maxWidth = MediaQuery.of(context).size.width /
        (word.length + 2); // Add padding factor
    maxWidth =
        maxWidth.clamp(30.0, 60.0); // Clamp between min/max reasonable width

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4.0,
      runSpacing: 4.0,
      children: word.split('').map((letter) {
        final bool isGuessed = guessedLetters.contains(letter.toUpperCase());
        final displayLetter = isGuessed
            ? letter.toUpperCase()
            : ''; // Show letter or nothing (blank)

        return Container(
          width: maxWidth * 0.8, // Use a portion of the max width
          height: maxWidth, // Maintain aspect ratio roughly
          margin: const EdgeInsets.symmetric(horizontal: 2.0),
          padding: const EdgeInsets.only(bottom: 4.0), // Padding for the line
          decoration: BoxDecoration(
            border: Border(
                bottom:
                    BorderSide(color: Colors.blueGrey.shade300, width: 3.0)),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                displayLetter,
                style: const TextStyle(
                  fontSize: 36.0, // Start with a larger font size
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple, // More engaging color
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

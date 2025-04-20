import 'package:flutter/material.dart';

class Keyboard extends StatelessWidget {
  final Function(String) onLetterPressed;
  final Set<String> guessedLetters;
  final String wordToGuess;

  const Keyboard({
    super.key,
    required this.onLetterPressed,
    required this.guessedLetters,
    required this.wordToGuess,
  });

  // Standard English alphabet
  static const List<String> _alphabet = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6.0,
      runSpacing: 6.0,
      children: _alphabet.map((letter) {
        final bool alreadyGuessed = guessedLetters.contains(letter);

        Color buttonColor = Colors.lightBlue.shade300;
        Color textColor = Colors.white;

        if (alreadyGuessed) {
          buttonColor = Colors.grey.shade400;
          textColor = Colors.grey.shade700;
        }

        return ElevatedButton(
          onPressed: alreadyGuessed ? null : () => onLetterPressed(letter),
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: textColor,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6.0),
            ),
            elevation: alreadyGuessed ? 0 : 3.0,
          ),
          child: Text(letter),
        );
      }).toList(),
    );
  }
}

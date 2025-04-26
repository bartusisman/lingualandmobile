import 'package:flutter/material.dart';
import 'voice_game.dart';

/// This is a compatibility shim for any code that might reference the old launcher
class PronunciationGameLauncher extends StatelessWidget {
  final Function(bool didComplete)? onGameComplete;
  final String? wordToPronounce; // Not used but kept for compatibility

  const PronunciationGameLauncher({
    Key? key,
    this.onGameComplete,
    this.wordToPronounce,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Simply redirect to the new voice game
    return const VoiceGame();
  }
}

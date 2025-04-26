import 'package:speech_to_text/speech_to_text.dart';
import 'dart:async';

class PronunciationGameService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  String _lastRecognizedText = "";
  bool _lastMatchResult = false; // Store the latest match result

  /// Initialize the speech recognition service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    _isInitialized = await _speechToText.initialize(
      onError: (error) => print('Speech recognition error: $error'),
      onStatus: (status) => print('Speech recognition status: $status'),
    );

    return _isInitialized;
  }

  /// Check if the spoken text matches the target word
  /// Returns true if the words match (case-insensitive)
  Future<bool> checkPronunciation(String targetWord) async {
    if (!_isInitialized) {
      bool initialized = await initialize();
      if (!initialized) {
        print('Could not initialize speech recognition');
        return false;
      }
    }

    // Reset state from previous attempts
    _lastRecognizedText = "";
    _lastMatchResult = false;

    // Create a completer to resolve when we get a definite result
    final completer = Completer<bool>();

    // Track if any match was found
    bool anyMatchFound = false;

    // Cancel any ongoing listening
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    // Start listening
    await _speechToText.listen(
      onResult: (result) {
        // Use the most recent recognized words for comparison
        String recognizedText = result.recognizedWords.toLowerCase().trim();
        String target = targetWord.toLowerCase().trim();

        // Store the latest recognized text
        _lastRecognizedText = recognizedText;

        // Simple string comparison
        bool currentMatch = recognizedText == target;

        // For better user experience, also match if the recognized text contains the target word
        if (!currentMatch) {
          // Check if recognized text contains the target word as a whole word
          final words = recognizedText.split(' ');
          if (words.contains(target)) {
            currentMatch = true;
          }
          // Also match if the target word is clearly included in the recognized text
          else if (recognizedText.contains(target)) {
            currentMatch = true;
          }
        }

        // Store latest match result
        _lastMatchResult = currentMatch;

        // If we find a match, remember it
        if (currentMatch) {
          anyMatchFound = true;
        }

        print(
            'Recognized: "$recognizedText", Target: "$target", Match: $currentMatch');

        // If this is a final result (not partial) and recognition is complete
        if (result.finalResult) {
          // Prioritize a positive match - if we ever got a match, consider it successful
          bool finalResult = anyMatchFound || currentMatch;

          // Only complete if not already completed
          if (!completer.isCompleted) {
            print(
                'Final recognition with result: $finalResult for word "$targetWord"');
            completer.complete(finalResult);
          }
        }
      },
      listenFor: const Duration(seconds: 5),
      pauseFor: const Duration(seconds: 2),
      cancelOnError: true,
      partialResults: true,
    );

    // Set a timeout to ensure we don't wait forever
    Future.delayed(const Duration(seconds: 6), () {
      if (!completer.isCompleted) {
        // Use any match we found before timing out
        print(
            'Recognition timed out. Using best match: $anyMatchFound for word "$targetWord"');
        completer.complete(anyMatchFound || _lastMatchResult);
      }
    });

    // Wait for either a definite result or timeout
    bool finalResult = await completer.future;

    // Make sure speech recognition is stopped
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    print('Returning final result: $finalResult for word "$targetWord"');
    return finalResult;
  }

  /// Stop speech recognition if it's active
  Future<void> stop() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }
  }

  /// Check if speech recognition is currently active
  bool get isListening => _speechToText.isListening;

  /// Get the last recognized text
  String get lastRecognizedText => _lastRecognizedText;
}

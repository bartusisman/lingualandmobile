import 'package:speech_to_text/speech_to_text.dart';

class PronunciationGameService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  String _lastRecognizedText = "";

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
    bool recognitionResult = false;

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
        recognitionResult = recognizedText == target;

        // For better user experience, also match if the recognized text contains the target word
        if (!recognitionResult) {
          // Check if recognized text contains the target word as a whole word
          final words = recognizedText.split(' ');
          if (words.contains(target)) {
            recognitionResult = true;
          }
          // Also match if the target word is clearly included in the recognized text
          else if (recognizedText.contains(target)) {
            recognitionResult = true;
          }
        }

        print(
            'Recognized: "$recognizedText", Target: "$target", Match: $recognitionResult');
      },
      listenFor: Duration(seconds: 5),
      pauseFor: Duration(seconds: 2), // Reduced pause time
      cancelOnError: true,
      partialResults: true,
    );

    // Wait for the speech recognition to complete - shorter timeout
    await Future.delayed(Duration(seconds: 4));

    // Stop listening and ensure it's fully stopped
    await _speechToText.stop();

    print(
        'Final recognition result: $recognitionResult for word "$targetWord"');
    return recognitionResult;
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

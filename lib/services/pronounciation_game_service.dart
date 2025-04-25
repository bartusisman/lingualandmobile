import 'package:speech_to_text/speech_to_text.dart';

class PronunciationGameService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;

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

    // Start listening
    bool recognitionResult = false;

    await _speechToText.listen(
      onResult: (result) {
        // Use the most recent recognized words for comparison
        String recognizedText = result.recognizedWords.toLowerCase().trim();
        String target = targetWord.toLowerCase().trim();

        // Simple string comparison
        recognitionResult = recognizedText == target;

        // For better user experience, also match if the recognized text contains the target word
        if (!recognitionResult && recognizedText.contains(target)) {
          recognitionResult = true;
        }

        print(
            'Recognized: "$recognizedText", Target: "$target", Match: $recognitionResult');
      },
      listenFor: Duration(seconds: 5),
      pauseFor: Duration(seconds: 3),
      cancelOnError: true,
      partialResults: true,
    );

    // Wait for the speech recognition to complete
    await Future.delayed(Duration(seconds: 5));

    // Stop listening
    await _speechToText.stop();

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
}

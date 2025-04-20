import 'dart:math';

// This list serves as a fallback if fetching from the API fails.
List<String> _fallbackWords = [
  'FLUTTER',
  'DART',
  'MOBILE',
  'DEVELOPMENT',
  'ANDROID',
  'APPLE',
  'HELLO',
  'WORLD',
  'CHILDREN',
  'LEARNING',
  'SCHOOL',
  'FRIEND',
  'HAPPY',
  'SUNNY',
  'FLOWER',
];

// Function to get the fallback list
List<String> getWordList() {
  // Return a copy to prevent modification of the original list
  return List<String>.from(_fallbackWords);
}

// Keep the random function if needed elsewhere, otherwise it can be removed
// as the game screen now handles random selection.
String getRandomFallbackWord() {
  final random = Random();
  if (_fallbackWords.isEmpty) return "EMPTY"; // Handle empty fallback
  return _fallbackWords[random.nextInt(_fallbackWords.length)];
}

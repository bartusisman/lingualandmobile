import 'package:flutter/material.dart';

class PronunciationGame extends StatefulWidget {
  const PronunciationGame({Key? key}) : super(key: key);

  @override
  State<PronunciationGame> createState() => _PronunciationGameState();
}

class _PronunciationGameState extends State<PronunciationGame> {
  final List<WordItem> _words = [
    WordItem(word: 'Apple', imageUrl: 'assets/images/apple.png'),
    WordItem(word: 'Banana', imageUrl: 'assets/images/banana.png'),
    WordItem(word: 'Cat', imageUrl: 'assets/images/cat.png'),
    WordItem(word: 'Dog', imageUrl: 'assets/images/dog.png'),
    WordItem(word: 'Elephant', imageUrl: 'assets/images/elephant.png'),
  ];

  int _currentIndex = 0;
  bool _isRecording = false;
  String _feedbackMessage = '';
  bool _showFeedback = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronunciation Game'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Pronounce the word:',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Text(
              _words[_currentIndex].word,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  _words[_currentIndex].imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTapDown: (_) => _startRecording(),
              onTapUp: (_) => _stopRecording(),
              onTapCancel: () => _stopRecording(),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _isRecording ? Colors.red : Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mic,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _isRecording ? 'Recording...' : 'Hold to record',
              style: TextStyle(
                color: _isRecording ? Colors.red : Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            if (_showFeedback)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _feedbackMessage.contains('Great')
                      ? Colors.green.withOpacity(0.2)
                      : Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _feedbackMessage,
                  style: TextStyle(
                    color: _feedbackMessage.contains('Great')
                        ? Colors.green
                        : Colors.orange,
                    fontSize: 16,
                  ),
                ),
              ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _currentIndex > 0 ? _previousWord : null,
                  child: const Text('Previous'),
                ),
                ElevatedButton(
                  onPressed:
                      _currentIndex < _words.length - 1 ? _nextWord : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _showFeedback = false;
    });
    // Here you would implement actual speech recognition
  }

  void _stopRecording() {
    if (!_isRecording) return;

    setState(() {
      _isRecording = false;
      _showFeedback = true;

      // Simulate feedback (in a real app, this would come from speech recognition)
      if (_currentIndex % 2 == 0) {
        _feedbackMessage = 'Great job! Your pronunciation is excellent.';
      } else {
        _feedbackMessage = 'Try again. Focus on the vowel sounds.';
      }
    });
  }

  void _nextWord() {
    setState(() {
      _currentIndex++;
      _showFeedback = false;
    });
  }

  void _previousWord() {
    setState(() {
      _currentIndex--;
      _showFeedback = false;
    });
  }
}

class WordItem {
  final String word;
  final String imageUrl;

  WordItem({required this.word, required this.imageUrl});
}

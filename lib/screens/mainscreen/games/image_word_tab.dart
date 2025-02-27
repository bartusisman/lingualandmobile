import 'package:flutter/material.dart';

class ImageWordTab extends StatefulWidget {
  const ImageWordTab({Key? key}) : super(key: key);

  @override
  State<ImageWordTab> createState() => _ImageWordTabState();
}

class _ImageWordTabState extends State<ImageWordTab> {
  final List<WordImagePair> _pairs = [
    WordImagePair(word: 'Apple', imageUrl: 'assets/images/apple.png'),
    WordImagePair(word: 'Banana', imageUrl: 'assets/images/banana.png'),
    WordImagePair(word: 'Cat', imageUrl: 'assets/images/cat.png'),
    WordImagePair(word: 'Dog', imageUrl: 'assets/images/dog.png'),
    WordImagePair(word: 'Elephant', imageUrl: 'assets/images/elephant.png'),
    WordImagePair(word: 'Fish', imageUrl: 'assets/images/fish.png'),
    WordImagePair(word: 'Giraffe', imageUrl: 'assets/images/giraffe.png'),
    WordImagePair(word: 'Horse', imageUrl: 'assets/images/horse.png'),
  ];

  late List<WordImagePair> _currentRoundPairs;
  late List<String> _shuffledWords;
  final Map<String, String?> _selectedPairs = {};
  int _score = 0;
  bool _gameCompleted = false;

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  void _startNewRound() {
    // Select 4 random pairs for this round
    _pairs.shuffle();
    _currentRoundPairs = _pairs.take(4).toList();

    // Create shuffled list of words
    _shuffledWords = _currentRoundPairs.map((pair) => pair.word).toList();
    _shuffledWords.shuffle();

    _selectedPairs.clear();
    _gameCompleted = false;
  }

  void _selectWord(String word) {
    if (_selectedPairs.containsKey(word) ||
        _selectedPairs.containsValue(word)) {
      return;
    }

    setState(() {
      // Find the first empty slot and assign the word
      for (var pair in _currentRoundPairs) {
        if (!_selectedPairs.containsKey(pair.word)) {
          _selectedPairs[pair.word] = word;
          break;
        }
      }

      // Check if all pairs are selected
      if (_selectedPairs.length == _currentRoundPairs.length) {
        _checkAnswers();
      }
    });
  }

  void _checkAnswers() {
    int correctAnswers = 0;

    for (var pair in _currentRoundPairs) {
      if (_selectedPairs[pair.word] == pair.word) {
        correctAnswers++;
      }
    }

    setState(() {
      _score += correctAnswers;
      _gameCompleted = true;
    });
  }

  void _resetSelection(String originalWord) {
    setState(() {
      _selectedPairs.remove(originalWord);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Word Matching'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Score: $_score',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _currentRoundPairs.length,
                itemBuilder: (context, index) {
                  final pair = _currentRoundPairs[index];
                  final selectedWord = _selectedPairs[pair.word];

                  return GestureDetector(
                    onTap: selectedWord != null
                        ? () => _resetSelection(pair.word)
                        : null,
                    child: Card(
                      elevation: 4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Image.asset(
                              pair.imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  size: 50,
                                  color: Colors.grey,
                                );
                              },
                            ),
                          ),
                          Container(
                            height: 40,
                            alignment: Alignment.center,
                            color: selectedWord != null
                                ? selectedWord == pair.word
                                    ? Colors.green.withOpacity(0.3)
                                    : Colors.red.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.2),
                            child: Text(
                              selectedWord ?? 'Select a word',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _shuffledWords.map((word) {
                final isSelected = _selectedPairs.containsValue(word);

                return ElevatedButton(
                  onPressed: isSelected || _gameCompleted
                      ? null
                      : () => _selectWord(word),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected ? Colors.grey : null,
                  ),
                  child: Text(word),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            if (_gameCompleted)
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _startNewRound();
                  });
                },
                child: const Text('Next Round'),
              ),
          ],
        ),
      ),
    );
  }
}

class WordImagePair {
  final String word;
  final String imageUrl;

  WordImagePair({required this.word, required this.imageUrl});
}

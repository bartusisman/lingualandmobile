import 'package:flutter/material.dart';
import 'flappy_pronounciation_game.dart';

class PronunciationGameLauncher extends StatelessWidget {
  final List<String> wordList;

  const PronunciationGameLauncher({
    Key? key,
    required this.wordList,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (wordList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Could not load words for the game.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronunciation Game'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Pronunciation Flappy Bird',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Help the bird fly through the gates by pronouncing words correctly!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Icon(
                  Icons.keyboard_voice,
                  size: 80,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'Game Rules:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '• The bird tries to pass through gates\n'
              '• Tap the microphone button to pronounce words\n'
              '• If pronounced correctly, the bird will pass through\n'
              '• Pass through all 8 gates to win!',
              style: TextStyle(fontSize: 16),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        FlappyPronunciationGame(wordList: wordList),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Start Game',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

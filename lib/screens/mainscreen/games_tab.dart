import 'package:flutter/material.dart';
import 'pronounciation_game.dart';

class GamesTab extends StatefulWidget {
  @override
  _GamesTabState createState() => _GamesTabState();
}

class _GamesTabState extends State<GamesTab> {
  Widget? selectedGame; // Initially null, shows game selection


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (selectedGame != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, size: 28, color: Colors.deepPurple),
                  onPressed: () {
                    setState(() {
                      selectedGame = null; // Go back to game selection
                    });
                  },
                ),
                Text("Back", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              ],
            ),
          ),
        Expanded(
          child: selectedGame ?? _buildGameOptions(),
        ),
      ],
    );
  }

  Widget _buildGameOptions() {
    const double buttonWidth = 250.0;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: buttonWidth,
            child: ElevatedButton(
              onPressed: () => setState(() => selectedGame = PronunciationGame()),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: Text("Pronunciation Game", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: buttonWidth,
            child: ElevatedButton(
              onPressed: () {}, // TODO: Implement Flappy Bird
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: Text("Flappy Bird", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: buttonWidth,
            child: ElevatedButton(
              onPressed: () {}, // TODO: Implement English Jumper
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              child: Text("English Jumper", style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

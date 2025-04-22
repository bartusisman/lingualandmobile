import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'grid_background_painter.dart'; // Reuse the grid painter
import 'hangman_game_screen.dart'; // To navigate back for 'Play Again'
import 'package:http/http.dart' as http;
class HangmanSummaryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> sessionResults;

  const HangmanSummaryScreen({
    super.key,
    required this.sessionResults,
  });

  Future<void> _setHangmanCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('jwt_token');

      await http.post(
        Uri.parse("https://lingualandbackend-development.up.railway.app/auth/set-hangman-played"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

    } catch (e) {
      print("❌ Sync or fetch error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalWords = sessionResults.length;
    int correctWords = sessionResults.where((r) => r['guessed'] == true).length;
    int totalMistakes =
        sessionResults.fold(0, (sum, r) => sum + (r['mistakes'] as int));

    //if more than half is correct send a request to the endpoint for setting the hangman game of the current module completed

    if (correctWords >= (totalWords / 2)) {
      // Call _setHangmanCompleted, but avoid doing it on every rebuild
      // Use addPostFrameCallback to ensure it only fires once
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setHangmanCompleted();
      });
    }


    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Summary'),
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false, // Remove back button
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: CustomPaint(
              painter: GridBackgroundPainter(),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Overall Stats
                Card(
                  elevation: 4,
                  color: Colors.white.withOpacity(0.9),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn('Words Played', totalWords.toString()),
                        _buildStatColumn(
                            'Correctly Guessed', '$correctWords / $totalWords'),
                        _buildStatColumn(
                            'Total Mistakes', totalMistakes.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Detailed Results Header
                const Text(
                  "Word Details",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple),
                ),
                const Divider(thickness: 1.5),

                // Detailed Results Table
                Expanded(
                  child: Container(
                    color: Colors.white.withOpacity(
                        0.85), // Slightly opaque background for list
                    child: ListView.builder(
                      itemCount: sessionResults.length,
                      itemBuilder: (context, index) {
                        final result = sessionResults[index];
                        final word = result['word'] as String;
                        final mistakes = result['mistakes'] as int;
                        final guessed = result['guessed'] as bool;

                        return ListTile(
                          leading: Icon(
                            guessed ? Icons.check_circle : Icons.cancel,
                            color: guessed ? Colors.green : Colors.red,
                            size: 30,
                          ),
                          title: Text(word,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w500)),
                          trailing: Text(
                            'Mistakes: $mistakes',
                            style: TextStyle(
                              fontSize: 16,
                              color: mistakes > 0
                                  ? Colors.redAccent
                                  : Colors.grey.shade700,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.replay),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      onPressed: () {
                        // Navigate back to a new game session
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const HangmanGameScreen(
                                    wordList: [],
                                  )),
                        );
                      },
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back to Games'),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey),
                      onPressed: () {
                        // Pop back to the screen before the game (e.g., SelfLearningTab)
                        Navigator.pop(context);
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

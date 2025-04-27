import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'grid_background_painter.dart'; // Reuse the grid painter
import 'hangman_game_screen.dart'; // To navigate back for 'Play Again'
import 'package:http/http.dart' as http;
import 'hangman_word_preview.dart';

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
        Uri.parse(
            "https://lingualandbackend-development.up.railway.app/auth/set-hangman-played"),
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

    // If more than half are correct, call _setHangmanCompleted once after build
    if (correctWords >= (totalWords / 2)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _setHangmanCompleted();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Summary'),
        backgroundColor: Colors.lightBlue,
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background grid
          Positioned.fill(
            child: CustomPaint(
              painter: GridBackgroundPainter(),
            ),
          ),

          // Foreground content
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
                      children: [
                        Expanded(
                          child: _buildStatColumn(
                              'Words Played', totalWords.toString()),
                        ),
                        Expanded(
                          child: _buildStatColumn(
                            'Correctly Guessed',
                            '$correctWords / $totalWords',
                          ),
                        ),
                        Expanded(
                          child: _buildStatColumn(
                              'Total Mistakes', totalMistakes.toString()),
                        ),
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
                    color: Colors.deepPurple,
                  ),
                ),
                const Divider(thickness: 1.5),

                // Word List
                Expanded(
                  child: Container(
                    color: Colors.white.withOpacity(0.85),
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
                          title: Text(
                            word,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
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

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.replay),
                        label: const Text('Play Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(
                              vertical: 12), // make them taller
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const HangmanWordPreviewScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10), // Add space between buttons
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back to Games'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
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

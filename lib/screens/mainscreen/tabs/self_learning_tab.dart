import 'package:flutter/material.dart';
import '../../../components/game_preview_card.dart';
import "../../quizscreen/quiz_question_screen.dart";
import '../games/hangman_game/hangman_game_screen.dart';
import '../games/hangman_game/hangman_word_preview.dart';
import '../games/pronounciation_game/flappy_game_onboard_screen.dart';

class SelfLearningTab extends StatelessWidget {
  const SelfLearningTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Light background for content area
            Container(
              color: Colors.grey[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section title
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Learning Games',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Improve your language skills through interactive games',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pronunciation game
                  GamePreviewCard(
                    title: 'Flappy Word',
                    description:
                        'Interactive flappy bird game where you navigate through obstacles by pronouncing words correctly.',
                    iconData: Icons.mic,
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FlappyGameOnboardScreen(),
                        ),
                      );
                    },
                  ),
                  GamePreviewCard(
                    title: 'Quiz Wizard',
                    description:
                        'An english quiz for your current module with which you can gain points to level up.',
                    iconData: Icons.question_mark,
                    color: Colors.deepOrange,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QuizQuestionScreen(),
                        ),
                      );
                    },
                  ),

                  // Hanging game
                  GamePreviewCard(
                    title: 'Hangman Game',
                    description:
                        'Classic hanging game designed to expand your vocabulary and spelling skills through challenge and fun.',
                    iconData: Icons.sentiment_very_dissatisfied,
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const HangmanWordPreviewScreen()),
                      );
                    },
                  ),

                  // Find the correct picture game
                  // GamePreviewCard(
                  //   title: 'Picture Match',
                  //   description:
                  //       'Test your vocabulary by matching words with the correct images in this fast-paced visual recognition game.',
                  //   iconData: Icons.image_search,
                  //   color: Colors.amber.shade700,
                  //   onTap: () {
                  //     // Navigate to picture matching game
                  //   },
                  // ),

                  // Story writing game
                  /*GamePreviewCard(
                    title: 'Story Crafter',
                    description:
                        'Create your own stories with AI assistance. Complete narratives using suggested words and receive personalized feedback.',
                    iconData: Icons.auto_stories,
                    color: Colors.blue,
                    onTap: () {
                      // Navigate to story writing game
                    },
                  ),*/

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../components/game_preview_card.dart';
import "../../quizscreen/quiz_question_screen.dart";
import '../games/hangman_game/hangman_game_screen.dart';
import '../games/hangman_game/hangman_word_preview.dart';
import '../games/pronounciation_game/voice_game.dart';

class SelfLearningTab extends StatelessWidget {
  const SelfLearningTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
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

              // Voice Pronunciation game
              GamePreviewCard(
                title: 'Voice Pronunciation',
                description:
                    'Interactive game where you improve your speaking skills by correctly pronouncing words.',
                iconData: Icons.mic,
                color: Colors.deepPurple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VoiceGame(),
                    ),
                  );
                },
              ),

              // Quiz Wizard game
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

              // Hangman Game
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
                      builder: (context) => const HangmanWordPreviewScreen(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class SelfLearningTab extends StatelessWidget {
  const SelfLearningTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Self Learning',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildLearningCard(
                    context,
                    'Vocabulary',
                    'Learn new words',
                    Icons.book,
                    Colors.purple,
                    () {
                      // Navigate to vocabulary learning
                    },
                  ),
                  _buildLearningCard(
                    context,
                    'Grammar',
                    'Improve your grammar',
                    Icons.school,
                    Colors.orange,
                    () {
                      // Navigate to grammar learning
                    },
                  ),
                  _buildLearningCard(
                    context,
                    'Reading',
                    'Practice reading skills',
                    Icons.menu_book,
                    Colors.teal,
                    () {
                      // Navigate to reading practice
                    },
                  ),
                  _buildLearningCard(
                    context,
                    'Listening',
                    'Enhance listening skills',
                    Icons.hearing,
                    Colors.indigo,
                    () {
                      // Navigate to listening practice
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

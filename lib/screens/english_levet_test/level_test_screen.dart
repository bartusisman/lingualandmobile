import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; // for json.decode
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/level_test_service.dart';

import '../../models/quiz_question.dart'; // wherever you define QuizQuestion
import '../mainscreen/main_page.dart';

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({Key? key}) : super(key: key);

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  // Track current question index (1-based)
  int _currentQuestionIndex = 1;

  // Hardcode your module ID or pass it in via constructor
  final int _moduleId = 46;

  int _score = 0;


  // The question data you receive from the API
  QuizQuestion? _currentQuestion;

  // Track which option the user selected for the current question
  String? _selectedOption;

  // For demonstration, a sample token
  // You should retrieve it from login response or SharedPreferences
  final String _token = 'SOME_AUTH_TOKEN';

  // Whether data is being fetched
  bool _isLoading = false;

  // Total number of questions
  final int _totalQuestions = 20;

  @override
  void initState() {
    super.initState();
    _fetchQuestion(_currentQuestionIndex);
  }

  // Fetch question from your API
  final LevelTestService _levelTestService = LevelTestService();

  Future<void> _fetchQuestion(int questionIndex) async {
    setState(() {
      _isLoading = true;
    });

    final question = await _levelTestService.fetchQuestion(
      moduleId: _moduleId,
      questionIndex: questionIndex,
    );

    setState(() {
      _currentQuestion = question;
      _selectedOption = null;
      _isLoading = false;
    });

    if (question == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load question.')),
      );
    }
  }

  // Called when user presses Next
  Future<void> _handleNext() async {
    if (_selectedOption != null && _currentQuestion != null) {
      // Check correctness
      String correctAnswerText = _currentQuestion!.correctOption.toLowerCase()
          .trim();
      String selectedText = _selectedOption!.toLowerCase().trim();

      String actualSelectedText = '';
      switch (selectedText) {
        case 'a':
          actualSelectedText = _currentQuestion!.optionA.toLowerCase().trim();
          break;
        case 'b':
          actualSelectedText = _currentQuestion!.optionB.toLowerCase().trim();
          break;
        case 'c':
          actualSelectedText = _currentQuestion!.optionC.toLowerCase().trim();
          break;
        case 'd':
          actualSelectedText = _currentQuestion!.optionD.toLowerCase().trim();
          break;
      }

      if (actualSelectedText == correctAnswerText) {
        setState(() {
          _score += 500;
        });
      }
    }

    // If user is on question 20, finishing test
    if (_currentQuestionIndex == _totalQuestions) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isTestCompleted', true);

      //according to this score set the english level

      if (_score < 2000) {
        String updatedLevel = await _levelTestService.setUserLevel(
            userLevel: "A1");
      }
      else if (2000 < _score && _score < 4000) {
        String updatedLevel = await _levelTestService.setUserLevel(
            userLevel: "A2");
      }
      else if (4000 < _score && _score < 6000) {
        String updatedLevel = await _levelTestService.setUserLevel(
            userLevel: "B1");
      }
      else if (6000 < _score &&  _score < 8000) {
        String updatedLevel = await _levelTestService.setUserLevel(
            userLevel: "B2");
      }
      else if (8000 < _score &&  _score < 10000) {
        String updatedLevel = await _levelTestService.setUserLevel(
            userLevel: "C1");
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainPage()),
      );
    } else {
      setState(() {
        _currentQuestionIndex++;
      });
      await _fetchQuestion(_currentQuestionIndex);
    }
  }


  @override
  Widget build(BuildContext context) {
    // If loading or no question found, handle those states
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // If _currentQuestion is null (e.g. no data from server):
    if (_currentQuestion == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Level Test')),
        body: const Center(child: Text('No question found.')),
      );
    }

    // Normal rendering if we have a question
    return Scaffold(
      appBar: AppBar(title: const Text('Level Test')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Question Text
            Text(
              'Q$_currentQuestionIndex. ${_currentQuestion!.question}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Radio buttons for each option
            RadioListTile<String>(
              title: Text(_currentQuestion!.optionA),
              value: 'A',
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
            ),
            RadioListTile<String>(
              title: Text(_currentQuestion!.optionB),
              value: 'B',
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
            ),
            RadioListTile<String>(
              title: Text(_currentQuestion!.optionC),
              value: 'C',
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
            ),
            RadioListTile<String>(
              title: Text(_currentQuestion!.optionD),
              value: 'D',
              groupValue: _selectedOption,
              onChanged: (value) {
                setState(() {
                  _selectedOption = value;
                });
              },
            ),

            const Spacer(),

            Text(
              'Score: $_score',
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green),
            ),
            const SizedBox(height: 10),

            // Next button
            ElevatedButton(
              onPressed: () {
                // TODO: Optionally check if _selectedOption is null
                // or check correctness. For now, we just proceed.
                _handleNext();
              },
              child: Text(
                _currentQuestionIndex == _totalQuestions ? 'Finish' : 'Next',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

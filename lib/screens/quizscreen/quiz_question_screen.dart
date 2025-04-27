import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/quiz_practice_question.dart';
import '../../services/quiz_question_service.dart';
import '../../services/user_service.dart';
import 'package:http/http.dart' as http;

class QuizQuestionScreen extends StatefulWidget {
  const QuizQuestionScreen({super.key});

  @override
  State<QuizQuestionScreen> createState() => _QuizQuestionScreenState();
}

class _QuizQuestionScreenState extends State<QuizQuestionScreen> {
  final QuizPracticeQuestionService _quizService = QuizPracticeQuestionService();
  final UserService _userService = UserService();

  int _currentQuestionIndex = 1;
  int _correctCount = 0;
  bool _isLoading = true;
  bool _showFeedback = false;
  bool _isCorrect = false;

  QuizPracticeQuestion? _currentQuestion;
  String? _selectedOption;
  String? _moduleName;
  final int _totalQuestions = 10;

  @override
  void initState() {
    super.initState();
    _loadModuleAndFetchQuestion();
  }

  Future<void> _loadModuleAndFetchQuestion() async {
    final module = await _userService.getCurrentModule();
    if (module != null && !module.contains("Error")) {
      setState(() {
        _moduleName = module;
      });
      await _fetchQuestion(_currentQuestionIndex);
    }
  }

  Future<void> _fetchQuestion(int index) async {
    setState(() => _isLoading = true);
    final question = await _quizService.fetchQuizPracticeQuestion(
      moduleName: _moduleName!,
      questionIndex: index,
    );



    setState(() {
      _currentQuestion = question;
      _selectedOption = null;
      _showFeedback = false;
      _isLoading = false;
    });

    print('Correct option for Q$index: ${_currentQuestion!.correctOption}');

    if (question == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't load question")),
      );
    }
  }


  Future<void> _setQuizCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('jwt_token');

      await http.post(
        Uri.parse("https://lingualandbackend-development.up.railway.app/auth/set-quiz-wizard-done"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

    } catch (e) {
      print("❌ Sync or fetch error: $e");
    }
  }

  void _handleOptionSelect(String value) {
    if (_selectedOption != null) return;

    setState(() {
      _selectedOption = value;
    });

    // Get the actual text of the selected option
    String selectedText = '';
    switch (value) {
      case 'A':
        selectedText = _currentQuestion!.optionA.trim().toLowerCase();
        break;
      case 'B':
        selectedText = _currentQuestion!.optionB.trim().toLowerCase();
        break;
      case 'C':
        selectedText = _currentQuestion!.optionC.trim().toLowerCase();
        break;
      case 'D':
        selectedText = _currentQuestion!.optionD.trim().toLowerCase();
        break;
    }

    // Compare to the correct answer text
    final correctText = _currentQuestion!.correctOption.trim().toLowerCase();
    final correct = selectedText == correctText;

    if (correct) {
      _correctCount++;
    }

    setState(() {
      _isCorrect = correct;
      _showFeedback = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      _goToNext();
    });
  }


  Future<void> _goToNext() async {
    if (_currentQuestionIndex == _totalQuestions) {
      await _quizService.incrementUserPoints(_correctCount * 10);

      if(_correctCount > 5){
        _setQuizCompleted();
      }

      // 🎉 Show congratulatory dialog
      await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Congratulations!"),
            content: Text(
              "You've completed the quiz.\n"
                  "Correct Answers: $_correctCount\n"
                  "Points Earned: ${_correctCount * 10}",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // close dialog
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );

      // ✅ Navigate back after closing the dialog
      Navigator.pop(context);
    } else {
      setState(() {
        _currentQuestionIndex++;
      });
      await _fetchQuestion(_currentQuestionIndex);
    }
  }


  Color _getOptionColor(String optionLabel) {
    if (!_showFeedback) return Colors.white;

    // Get the actual option text
    String text = '';
    switch (optionLabel) {
      case 'A':
        text = _currentQuestion!.optionA.trim().toLowerCase();
        break;
      case 'B':
        text = _currentQuestion!.optionB.trim().toLowerCase();
        break;
      case 'C':
        text = _currentQuestion!.optionC.trim().toLowerCase();
        break;
      case 'D':
        text = _currentQuestion!.optionD.trim().toLowerCase();
        break;
    }

    final correctText = _currentQuestion!.correctOption.trim().toLowerCase();

    if (text == correctText) {
      return Colors.green.shade100;
    }

    if (optionLabel == _selectedOption && text != correctText) {
      return Colors.red.shade100;
    }

    return Colors.white;
  }

  Widget _buildOptionTile(String label, String optionText) {
    return Card(
      color: _getOptionColor(label),
      child: RadioListTile<String>(
        title: Text(optionText),
        value: label,
        groupValue: _selectedOption,
        onChanged: _selectedOption == null ? (val) => _handleOptionSelect(val!) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _currentQuestion == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Practice Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Q$_currentQuestionIndex. ${_currentQuestion!.question}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            if (_currentQuestion!.imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: SizedBox(
                  height: 150,
                  width: 250,
                  child: Image.network(
                    _currentQuestion!.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Text('Image failed to load');
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
                ),
              ),
            const SizedBox(height: 16),

            _buildOptionTile('A', _currentQuestion!.optionA),
            _buildOptionTile('B', _currentQuestion!.optionB),
            _buildOptionTile('C', _currentQuestion!.optionC),
            _buildOptionTile('D', _currentQuestion!.optionD),

            const Spacer(),

            Text(
              'Correct Answers: $_correctCount',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

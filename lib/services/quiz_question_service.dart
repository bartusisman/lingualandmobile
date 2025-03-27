import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_practice_question.dart'; // Adjust path as necessary

class QuizPracticeQuestionService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    headers: {"Content-Type": "application/json"},
  ));

  Future<QuizPracticeQuestion?> fetchQuizPracticeQuestion({
    required String moduleName,
    required int questionIndex,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception("No authentication token found.");
      }

      final response = await _dio.get(
        '/vocabulary/quiz-question/',
        queryParameters: {
          'module': moduleName,
          'index': questionIndex.toString(),
        },
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      final data = response.data;
      return QuizPracticeQuestion.fromJson(data);
    } catch (e) {
      print('Error fetching quiz practice question: $e');
      return null;
    }
  }

  Future<void> incrementUserPoints(int points) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception("No auth token.");
      }

      await _dio.post(
        '/auth/increase-points',
        data: {"points": points},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
    } catch (e) {
      print('Error increasing user points: $e');
    }
  }

}

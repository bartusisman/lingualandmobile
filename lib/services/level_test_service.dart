import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quiz_question.dart'; // Adjust path based on your structure

class LevelTestService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    followRedirects: true,
    headers: {"Content-Type": "application/json"},
  ));

  Future<QuizQuestion?> fetchQuestion(
      {required int moduleId, required int questionIndex}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception("No authentication token found.");
      }

      final response = await _dio.get(
        '/levelsystem/leveltestquestions/$moduleId/$questionIndex',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final List questions = response.data['questions'];
      if (questions.isEmpty) return null;

      return QuizQuestion.fromJson(questions.first);
    } catch (e) {
      print('Error fetching question: $e');
      return null;
    }
  }

  Future<String> setUserLevel({required String userLevel}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception("No authentication token found.");
      }

      final response = await _dio.post('/levelsystem/englishlevel/',
          options: Options(headers: {"Authorization": "Bearer $token"}),
          data: {"level": userLevel});

      final String updatedUserLevel = response.data['level'];
      final int updatedScore = response.data['updated_score'];

      return updatedUserLevel;
    } catch (e) {
      print('Error fetching question: $e');
      return "error";
    }
  }
}

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatbotService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    followRedirects: true, // Ensures session continuity
    headers: {"Content-Type": "application/json"},
  ));

  Future<String?> sendMessage(String message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return "Error: No authentication token found.";
      }

      Response response = await _dio.post(
        '/chat/ask-to-openai',
        options: Options(headers: {"Authorization": "Bearer $token"}),
        data: {"prompt": message}, // Only send new message, session stores history
      );

      String scoreState = response.data["score_state"] ?? "No response from AI";

      //we can use this score state to notify the user that she gained score or not.

      return response.data['message'] ?? "No response from AI";
    } catch (e) {
      return "Oops! Something went wrong. Please try again.";
    }
  }

  Future<void> clearChat() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null) return;

    await _dio.post(
      '/chat/clear-session',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }
}

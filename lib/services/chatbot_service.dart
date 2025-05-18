import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatbotService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://127.0.0.1:8080/v1',
    headers: {"Content-Type": "application/json"},
  ));

  final List<Map<String, String>> _messages = [
    {"role": "system", "content": "You are a helpful assistant."}
  ];

  Future<String?> sendMessage(String message) async {
    _messages.add({"role": "user", "content": message});

    try {
      final response = await _dio.post(
        '/chat/completions',
        data: {
          "model": "small_model",
          "messages": _messages,
          "stream": false,
        },
      );

      final reply = response.data["choices"][0]["message"]["content"];
      _messages.add({"role": "assistant", "content": reply});

      return reply;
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

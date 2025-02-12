import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PronunciationGameService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app/pronounciation',  // Adjust for your backend
    headers: {"Content-Type": "multipart/form-data"},
  ));

  Future<Map<String, dynamic>?> checkPronunciation(File audioFile, String word) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return {"error": "No authentication token found."};
      }

      FormData formData = FormData.fromMap({
        "audio": await MultipartFile.fromFile(audioFile.path, filename: "audio.mp3"),
        "word": word,
      });

      Response response = await _dio.post(
        '/game',
        options: Options(headers: {"Authorization": "Bearer $token"}),
        data: formData,
      );

      return response.data;
    } catch (e) {
      return {"error": "Error checking pronunciation: $e"};
    }
  }
}

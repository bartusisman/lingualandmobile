import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageWordService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app/image',
    headers: {"Content-Type": "application/json"},
  ));

  Future<String?> uploadImage(File imageFile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return "Error: No authentication token found.";
      }

      FormData formData = FormData.fromMap({
        "image": await MultipartFile.fromFile(imageFile.path),
      });

      Response response = await _dio.post(
        '/upload-image',
        options: Options(headers: {"Authorization": "Bearer $token"}),
        data: formData,
      );

      return response.data['recognized_object'] ?? "No word recognized.";
    } catch (e) {
      return "Error uploading image: $e";
    }
  }

  Future<List<String>> fetchWords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return [];
      }

      Response response = await _dio.get(
        '/words',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      return List<String>.from(response.data['words']);
    } catch (e) {
      return [];
    }
  }

  Future<String?> fetchImageOfWord(String word) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return null;
      }

      Response response = await _dio.get(
        '/image/$word',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      return response.data['image']; // Returns Base64 string
    } catch (e) {
      return null;
    }
  }
}

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
class UserService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    headers: {"Content-Type": "application/json"},
  ));

  // Fetch user profile data
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return {"error": "No authentication token found."};
      }

      Response response = await _dio.get(
        '/auth/profile',
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        return {"error": "Failed to fetch user profile."};
      }
    } catch (e) {
      return {"error": "Error fetching user profile: $e"};
    }
  }


  Future<String?> getCurrentModule() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    if (token == null) {
      return "Error: No authentication token found.";
    }

    Response response = await _dio.get(
        '/auth/user-module',
        options: Options(headers: {"Authorization": "Bearer $token"})
    );

    String currentModule = response.data["module"];

    return currentModule;

  }

  // Get user level
  Future<String> getUserLevel() async {
    try {
      final userData = await getUserProfile();
      if (userData != null && !userData.containsKey('error')) {
        return userData['level'] ?? 'Beginner';
      }
      return 'Beginner';
    } catch (e) {
      return 'Beginner';
    }
  }

  // Get user progress
  Future<int> getUserProgress() async {
    try {
      final userData = await getUserProfile();
      if (userData != null && !userData.containsKey('error')) {
        return userData['progress'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  // Get user points/score
  Future<int> getUserPoints() async {
    try {
      final userData = await getUserProfile();
      if (userData != null && !userData.containsKey('error')) {
        return userData['points'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(Map<String, dynamic> updatedData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        return false;
      }

      Response response = await _dio.put(
        '/auth/profile',
        options: Options(headers: {"Authorization": "Bearer $token"}),
        data: updatedData,
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

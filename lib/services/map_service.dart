import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MapService {
  final String baseUrl = "https://lingualandbackend-development.up.railway.app/vocabulary";

  /// 🔓 Kullanıcı bir eyaleti tamamlayınca yeni komşu eyaletleri unlock eder
  Future<Map<String, List<String>>> getUnlockedStates([String tappedState = ""]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('jwt_token');
      if (token == null) {
        throw Exception("Error: No authentication token found.");
      }

      print("🔁 Getting unlocked states for: $tappedState");

      final response = await http.post(
        Uri.parse("$baseUrl/unlock-new-states"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"state": tappedState}),
      );

      print("📥 Status: ${response.statusCode}");
      print("📥 Body: ${response.body}");
      print("📥 Content-Type: ${response.headers['content-type']}");

      if (response.statusCode == 201 &&
          response.headers['content-type']?.contains('application/json') == true) {
        final jsonData = jsonDecode(response.body);

        return {
          "unlocked": List<String>.from(jsonData["unlocked_states"]),
          "completed": List<String>.from(jsonData["completed_states"]),
        };
      } else {
        throw Exception("Invalid API Response: Not JSON or wrong status code");
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }

  /// 🔁 Harita açıldığında otomatik olarak geçmişe göre unlock'ları düzeltir
  Future<Map<String, List<String>>> getFixedUnlockedStates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('jwt_token');
      if (token == null) {
        throw Exception("Error: No authentication token found.");
      }

      final response = await http.post(
        Uri.parse("$baseUrl/fix-unlocks"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("📥 Fix-unlocked-states response: ${response.statusCode}");
      print("📦 Body: ${response.body}");

      if (response.statusCode == 200 &&
          response.headers['content-type']?.contains('application/json') == true) {
        final jsonData = jsonDecode(response.body);
        return {
          "completed": List<String>.from(jsonData["completed_states"]),
          "unlocked": List<String>.from(jsonData["unlocked_states"]),
        };
      } else {
        throw Exception("Failed to fetch fixed unlocked states.");
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }
}

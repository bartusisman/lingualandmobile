import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MapService {
  final String apiUrl = "https://lingualandbackend-development.up.railway.app/vocabulary/unlock-new-states";

  final List<String> allStates = [
    "Alabama", "Alaska", "Arizona", "Arkansas", "California", "Colorado",
    "Connecticut", "Delaware", "Florida", "Georgia", "Hawaii", "Idaho",
    "Illinois", "Indiana", "Iowa", "Kansas", "Kentucky", "Louisiana",
    "Maine", "Maryland", "Massachusetts", "Michigan", "Minnesota",
    "Mississippi", "Missouri", "Montana", "Nebraska", "Nevada",
    "New Hampshire", "New Jersey", "New Mexico", "New York",
    "North Carolina", "North Dakota", "Ohio", "Oklahoma",
    "Oregon", "Pennsylvania", "Rhode Island", "South Carolina",
    "South Dakota", "Tennessee", "Texas", "Utah", "Vermont",
    "Virginia", "Washington", "West Virginia", "Wisconsin", "Wyoming"
  ];
  Future<List<String>> getUnlockedStates([String tappedState = ""]) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) {
      throw Exception("Error: No authentication token found.");
    }

    
    final Map<String, dynamic> requestBody = {
      "state": tappedState, 
    };

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(requestBody),
    );

    if (response.headers['content-type']?.contains('application/json') == true) {
      final jsonData = jsonDecode(response.body);
      if (jsonData.containsKey("completed_states")) {
        return List<String>.from(jsonData["completed_states"]);
      } else {
        throw Exception("Unexpected JSON format: missing 'completed_states' key");
      }
    } else {
      throw Exception("Invalid API Response: Not JSON");
    }
  } catch (e) {
    throw Exception("Network error: $e");
  }
}

}
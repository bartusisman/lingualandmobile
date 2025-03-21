import 'dart:convert';
import 'package:http/http.dart' as http;

class MapService {
  final String apiUrl = "https://lingualandbackend-development.up.railway.app/vocabulary/unlock-new-states"; 

  Future<List<String>> getUnlockedStates() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<String> states = List<String>.from(jsonDecode(response.body));
        return states;
      } else {
        throw Exception("Error ${response.statusCode}: Failed to load states");
      }
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }
}

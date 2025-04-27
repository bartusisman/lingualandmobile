import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VocabularyService {
  final Dio _dio = Dio(BaseOptions(
    // Using the production base URL as seen in module_screen.dart
    baseUrl: 'https://lingualandbackend-development.up.railway.app',
    headers: {"Content-Type": "application/json"},
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  // Cache for words fetched via token
  List<String>? _cachedWordList;
  Map<String, String>? _cachedWordImages; // Map to store word -> image_url
  DateTime? _cacheTimestamp;
  final Duration _cacheDuration =
      const Duration(minutes: 5); // Cache for 5 minutes

  // Fetches words for the module associated with the user's token
  Future<List<String>> getWordsForCurrentUserModule() async {
    // Check cache validity
    if (_cachedWordList != null &&
        _cacheTimestamp != null &&
        DateTime.now().difference(_cacheTimestamp!) < _cacheDuration) {
      print("Cache hit for current user module words.");
      return List<String>.from(_cachedWordList!); // Return copy
    }
    print(
        "Cache miss or expired. Fetching current user module words from backend...");

    try {
      // 1. Get the auth token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');
      if (token == null) {
        print("Error: No authentication token found.");
        return [];
      }

      // 2. Make the API call using the NEW endpoint
      const endpoint =
          '/vocabulary/current-module-words'; // Use the newly created endpoint
      print("Attempting to fetch from endpoint: $endpoint (using token)");

      final response = await _dio.get(
        endpoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      // 3. Process the response
      if (response.statusCode == 200 && response.data is List) {
        List<dynamic> rawData = response.data;
        List<String> words = [];
        Map<String, String> wordImages = {};

        if (rawData.isNotEmpty &&
            rawData.first is Map &&
            rawData.first.containsKey('word')) {
          // New response format with word and image_url
          for (var item in rawData) {
            final word = item['word'].toString().toUpperCase();
            words.add(word);

            // Store the image URL if available
            if (item.containsKey('image_url') && item['image_url'] != null) {
              wordImages[word] = item['image_url'].toString();
            }
          }
        } else {
          // Legacy format (just strings)
          words = List<String>.from(
              rawData.map((item) => item.toString().toUpperCase()));
        }

        if (words.isEmpty) {
          print(
              "Warning: Fetched 0 words for current user module from $endpoint.");
          _cachedWordList = []; // Cache empty list
          _cachedWordImages = {};
          _cacheTimestamp = DateTime.now();
          return [];
        }

        print(
            "Successfully fetched ${words.length} words for current user module from $endpoint. Caching.");
        _cachedWordList = words; // Store in cache
        _cachedWordImages = wordImages;
        _cacheTimestamp = DateTime.now();
        return List<String>.from(words); // Return a copy
      } else if (response.statusCode == 404) {
        print(
            "Error: Endpoint $endpoint not found on backend (404). Check backend routes.");
        _cachedWordList = null; // Don't cache 404s for this generic endpoint
        _cachedWordImages = null;
        _cacheTimestamp = null;
        return [];
      } else {
        print(
            "Error fetching words via token from $endpoint: Status ${response.statusCode}, Data: ${response.data}");
        _cachedWordList = null; // Clear cache on other errors
        _cachedWordImages = null;
        _cacheTimestamp = null;
        return [];
      }
    } catch (e) {
      // Define endpoint here as well for the error message
      const endpoint = '/vocabulary/current-module-words';
      print("Exception in getWordsForCurrentUserModule using $endpoint: $e");
      _cachedWordList = null;
      _cachedWordImages = null;
      _cacheTimestamp = null;
      if (e is DioException) {
        print("DioException Response: ${e.response}");
      }
      return [];
    }
  }

  // Get the image URL for a specific word
  String? getImageUrlForWord(String word) {
    if (_cachedWordImages == null || !_cachedWordImages!.containsKey(word)) {
      return null;
    }
    return _cachedWordImages![word];
  }

  // Get the entire word-image map
  Map<String, String> getWordImageMap() {
    if (_cachedWordImages == null) {
      return {};
    }
    return Map<String, String>.from(_cachedWordImages!);
  }

  // Clear the cache
  void clearCache() {
    _cachedWordList = null;
    _cachedWordImages = null;
    _cacheTimestamp = null;
    print("VocabularyService cache cleared.");
  }
}

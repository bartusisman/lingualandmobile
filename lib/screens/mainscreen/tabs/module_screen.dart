import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart'; // 🗣️ Sesli telaffuz için

class ModuleScreen extends StatefulWidget {
  final String state;

  const ModuleScreen({required this.state, Key? key}) : super(key: key);

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  String moduleName = "";
  List<String> words = [];
  Map<String, Map<String, dynamic>> wordStatus = {}; // memorize, pronounce, image_url
  bool isLoading = true;
  final FlutterTts flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    fetchModuleData();
  }

  Future<void> fetchModuleData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) return;

    final response = await http.get(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/get-words-by-state?state=${widget.state}"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List fetchedWords = data['words'];
      setState(() {
        moduleName = data['module_name'];
        for (var wordEntry in fetchedWords) {
          final word = wordEntry['word'];
          words.add(word);
          final fallbackImage = "https://source.unsplash.com/300x300/?$word";
          wordStatus[word] = {
            "memorize": wordEntry['is_memorized'] as bool? ?? false,
            "pronounce": wordEntry['is_pronounced'] as bool? ?? false,
            "image_url": wordEntry['image_url'] ?? fallbackImage,
          };
        }
        isLoading = false;
      });
    } else {
      print("❌ Error loading module data: ${response.body}");
    }
  }

  Future<void> _learnWord(String word, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) return;

    final response = await http.post(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/learn-word"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"word": word, "learning_type": type}),
    );

    if (response.statusCode == 201) {
      setState(() {
        wordStatus[word]![type] = true;
      });
    } else {
      print("❌ Learn word failed: ${response.body}");
    }
  }

  Future<void> _speak(String text) async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setPitch(1.0);
    await flutterTts.speak(text);
  }

  bool get allWordsLearned {
    for (var status in wordStatus.values) {
      if (!(status["memorize"] == true && status["pronounce"] == true)) return false;
    }
    return true;
  }

  Future<void> _completeModule() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');
    if (token == null) return;

    final completeResponse = await http.post(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/update-progress"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"state": widget.state}),
    );

    final unlockResponse = await http.post(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/unlock-new-states"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"state": widget.state}),
    );

    if ((completeResponse.statusCode == 201 || completeResponse.statusCode == 200) &&
        (unlockResponse.statusCode == 201 || unlockResponse.statusCode == 200)) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error completing module")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Module: $moduleName")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "Learn these words to complete the $moduleName module!",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: words.length,
                    itemBuilder: (context, index) {
                      final word = words[index];
                      final status = wordStatus[word]!;

                      print("📸 Image URL for $word: ${status['image_url']}");  // Bunu ekle

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(word, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.volume_up),
                                    onPressed: () => _speak(word),
                                  )
                                ],
                              ),
                              if (status['image_url'] != null && status['image_url'] != "")
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.asset(
                                      'assets/images/${moduleName.toLowerCase().replaceAll(" ", "_")}/${word.toLowerCase()}.jpg',
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                        const Text("Image not available"),
                                    ),    
              

                                  ),
                                ),
                              Row(
                                children: [
                                  Checkbox(
                                    value: status["memorize"],
                                    onChanged: status["memorize"]
                                        ? null
                                        : (_) => _learnWord(word, "memorize"),
                                  ),
                                  const Text("I memorized"),
                                  const SizedBox(width: 16),
                                  Checkbox(
                                    value: status["pronounce"],
                                    onChanged: status["pronounce"]
                                        ? null
                                        : (_) => _learnWord(word, "pronounce"),
                                  ),
                                  const Text("I pronounced"),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                ElevatedButton(
                  onPressed: allWordsLearned ? _completeModule : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Complete Module"),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }
}

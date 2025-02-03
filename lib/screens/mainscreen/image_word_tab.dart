import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/image_word_service.dart';
import 'dart:convert';

class ImageWordTab extends StatefulWidget {
  @override
  _ImageWordTabState createState() => _ImageWordTabState();
}

class _ImageWordTabState extends State<ImageWordTab> {
  final ImageWordService _imageWordService = ImageWordService();
  List<String> _words = [];
  String? _base64Image;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchWords();
  }

  Future<void> _fetchWords() async {
    List<String> words = await _imageWordService.fetchWords();
    setState(() {
      _words = words;
    });
  }

  Future<void> _uploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() => _isLoading = true);

      File imageFile = File(pickedFile.path);
      String? recognizedWord = await _imageWordService.uploadImage(imageFile);

      setState(() => _isLoading = false);

      if (recognizedWord != null) {
        _showWordDialog(recognizedWord);
        _fetchWords(); // Refresh the word list
      }
    }
  }

  void _showWordDialog(String word) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Recognized Word"),
        content: Text(word),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchImageForWord(String word) async {
    setState(() => _isLoading = true);
    String? imageUrl = await _imageWordService.fetchImageOfWord(word);
    setState(() {
      _isLoading = false;
     _base64Image  = imageUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: ElevatedButton(
            onPressed: _uploadImage,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text("Upload Image", style: TextStyle(fontSize: 18)),
          ),
        ),

        if (_isLoading) CircularProgressIndicator(),

        Expanded(
          child: ListView.builder(
            itemCount: _words.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(_words[index], style: TextStyle(fontSize: 18)),
                trailing: Icon(Icons.image, color: Colors.deepPurple),
                onTap: () => _fetchImageForWord(_words[index]),
              );
            },
          ),
        ),

        if (_base64Image != null)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Image.memory(
              base64Decode(_base64Image!),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
      ],
    );
  }
}

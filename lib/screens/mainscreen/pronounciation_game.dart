import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/pronounciation_game_service.dart';

class PronunciationGame extends StatefulWidget {
  @override
  _PronunciationGameState createState() => _PronunciationGameState();
}

class _PronunciationGameState extends State<PronunciationGame> {
  final PronunciationGameService _gameService = PronunciationGameService();
  FlutterSoundRecorder? _audioRecorder;
  bool _isRecording = false;
  File? _audioFile;
  List<String> _words = ["apple", "banana", "orange", "elephant", "computer"];
  String? _selectedWord;
  bool _isLoading = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _audioRecorder = FlutterSoundRecorder();
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    await _audioRecorder!.openRecorder();
    await Permission.microphone.request();
  }

  Future<void> _startRecording() async {
    if (!_audioRecorder!.isRecording) {
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/recording.aac';

      await _audioRecorder!.startRecorder(
        toFile: filePath,
        codec: Codec.aacMP4,  // ✅ Use AAC instead of default
      );
      setState(() {
        _isRecording = true;
        _audioFile = File(filePath);
      });
    }
  }

  Future<void> _stopRecording() async {
    if (_audioRecorder!.isRecording) {
      await _audioRecorder!.stopRecorder();
      setState(() {
        _isRecording = false;
      });
      if (_audioFile != null && _selectedWord != null) {
        _uploadAudio();
      }
    }
  }

  Future<void> _uploadAudio() async {
    if (_audioFile == null || _selectedWord == null) return;

    setState(() => _isLoading = true);
    var result = await _gameService.checkPronunciation(_audioFile!, _selectedWord!);

    setState(() {
      _isLoading = false;
      _result = result;
    });

    // ✅ Call `_showResultDialog()` separately
    if (_result != null) {
      Future.delayed(Duration(milliseconds: 300), () {
        _showResultDialog();  // Show the dialog after state update
      });
    }
  }


  void _showResultDialog() {
    if (_result == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pronunciation Result"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Transcribed Text: ${_result!['transcribed_text']}"),
            Text("Target Word: ${_result!['target_word']}"),
            Text("Accuracy Score: ${_result!['similarity_score']}"),
            Text(
              _result!['is_correct'] ? "✅ Correct!" : "❌ Incorrect!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _result!['is_correct'] ? Colors.green : Colors.red),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _audioRecorder!.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_selectedWord == null)
          Expanded(
            child: ListView.builder(
              itemCount: _words.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_words[index], style: TextStyle(fontSize: 18)),
                  trailing: Icon(Icons.mic, color: Colors.deepPurple),
                  onTap: () => setState(() => _selectedWord = _words[index]),
                );
              },
            ),
          )
        else
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Say: $_selectedWord", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _startRecording,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                child: Text(
                  _isRecording ? "Recording..." : "Start Recording",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _stopRecording,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text("Stop Recording & Submit", style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
              if (_isLoading) CircularProgressIndicator(),
              TextButton(
                onPressed: () => setState(() => _selectedWord = null),
                child: Text("Choose Another Word", style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
              ),
            ],
          ),
      ],
    );
  }
}

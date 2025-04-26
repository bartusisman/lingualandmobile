import 'package:flutter/material.dart';
import 'package:lingualandfrontend/services/pronounciation_game_service.dart';

class VoiceRecognitionComponent extends StatefulWidget {
  /// The word that needs to be pronounced
  final String targetWord;

  /// Callback when the pronunciation is correct
  final Function(bool) onPronunciationResult;

  /// Button color when not active
  final Color inactiveColor;

  /// Button color when listening
  final Color listeningColor;

  /// Button color when pronunciation is correct
  final Color successColor;

  /// Callback when microphone is pressed
  final VoidCallback? onMicPress;

  /// Callback when microphone is released
  final VoidCallback? onMicRelease;

  const VoiceRecognitionComponent({
    Key? key,
    required this.targetWord,
    required this.onPronunciationResult,
    this.inactiveColor = Colors.blue,
    this.listeningColor = Colors.red,
    this.successColor = Colors.green,
    this.onMicPress,
    this.onMicRelease,
  }) : super(key: key);

  @override
  State<VoiceRecognitionComponent> createState() =>
      _VoiceRecognitionComponentState();
}

class _VoiceRecognitionComponentState extends State<VoiceRecognitionComponent>
    with SingleTickerProviderStateMixin {
  final PronunciationGameService _speechService = PronunciationGameService();
  late AnimationController _animationController;
  bool _isListening = false;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _initSpeechRecognition();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _speechService.stop();
    super.dispose();
  }

  Future<void> _initSpeechRecognition() async {
    await _speechService.initialize();
  }

  void _startListening() {
    if (_isListening || _isSuccess) return;

    // Call the onMicPress callback if provided
    widget.onMicPress?.call();

    setState(() {
      _isListening = true;
    });

    _animationController.forward();

    // Show feedback to user
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Listening...'),
        duration: Duration(seconds: 1),
      ),
    );

    // Check pronunciation
    _speechService.checkPronunciation(widget.targetWord).then((isCorrect) {
      if (!mounted) return;

      // Make sure we store the result to use it consistently
      final pronunciationWasCorrect = isCorrect;

      // Display recognition feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pronunciationWasCorrect
              ? 'Good job! Correct pronunciation.'
              : 'Try again! Incorrect pronunciation.'),
          backgroundColor:
              pronunciationWasCorrect ? widget.successColor : Colors.red,
          duration: const Duration(seconds: 1),
        ),
      );

      if (pronunciationWasCorrect) {
        setState(() {
          _isSuccess = true;
        });

        // Notify parent widget
        Future.delayed(const Duration(milliseconds: 300), () {
          widget.onPronunciationResult(true);

          // Reset success state after a delay
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              setState(() {
                _isSuccess = false;
              });
            }
          });
        });
      } else {
        widget.onPronunciationResult(false);
      }
    }).catchError((e) {
      print('Speech recognition error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });
  }

  void _stopListening() {
    if (!_isListening) return;

    _speechService.stop();

    // Call the onMicRelease callback if provided
    widget.onMicRelease?.call();

    if (mounted) {
      setState(() {
        _isListening = false;
      });
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onLongPress: _startListening,
          onLongPressUp: _stopListening,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _isSuccess
                    ? widget.successColor
                    : _isListening
                        ? widget.listeningColor
                        : widget.inactiveColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isListening
              ? 'Recording... Release when done'
              : 'Hold the mic and say "${widget.targetWord}"',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (_speechService.lastRecognizedText.isNotEmpty && !_isSuccess)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Heard: "${_speechService.lastRecognizedText}"',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
      ],
    );
  }
}

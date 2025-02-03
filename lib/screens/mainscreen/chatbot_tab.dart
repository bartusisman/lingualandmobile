import 'package:flutter/material.dart';
import '../../services/chatbot_service.dart';

class ChatbotTab extends StatefulWidget {
  @override
  _ChatbotTabState createState() => _ChatbotTabState();
}

class _ChatbotTabState extends State<ChatbotTab> {
  final ChatbotService _chatbotService = ChatbotService();
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];

  void _sendMessage() async {
    String message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add({"text": message, "isUser": true});
    });

    _messageController.clear();

    String? response = await _chatbotService.sendMessage(message);
    setState(() {
      _messages.add({"text": response, "isUser": false});
    });
  }

  void _clearChat() async {
    await _chatbotService.clearChat();
    setState(() {
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              return Align(
                alignment: msg['isUser'] ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: msg['isUser'] ? Colors.blue : Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(msg['text'] ?? "", style: TextStyle(color: msg['isUser'] ? Colors.white : Colors.black)),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: "Enter a message...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.send, color: Colors.blue),
                onPressed: _sendMessage,
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: _clearChat,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

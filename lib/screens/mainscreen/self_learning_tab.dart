import 'package:flutter/material.dart';
import 'chatbot_tab.dart';
import 'image_word_tab.dart';

class SelfLearningTab extends StatefulWidget {
  @override
  _SelfLearningTabState createState() => _SelfLearningTabState();
}

class _SelfLearningTabState extends State<SelfLearningTab> {
  Widget? selectedContent; // Initially null, shows options

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Show "Back" button only if content is selected
        if (selectedContent != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, size: 28, color: Colors.deepPurple),
                  onPressed: () {
                    setState(() {
                      selectedContent = null; // Go back to options view
                    });
                  },
                ),
                Text(
                  "Back",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                )
              ],
            ),
          ),

        Expanded(
          child: selectedContent ?? _buildOptions(), // Show content or options
        ),
      ],
    );
  }

  // **Options View**
  Widget _buildOptions() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 200, // Set the same width
            height: 60, // Set the same height
            child: ElevatedButton(
              onPressed: () => setState(() => selectedContent = ChatbotTab()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white, // Ensure text is visible
              ),
              child: Text("Chatbot", style: TextStyle(fontSize: 18)),
            ),
          ),
          SizedBox(height: 20), // Add spacing between buttons
          SizedBox(
            width: 200, // Same width as above
            height: 60, // Same height as above
            child: ElevatedButton(
              onPressed: () => setState(() => selectedContent = ImageWordTab()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: Text("Image-Word", style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}

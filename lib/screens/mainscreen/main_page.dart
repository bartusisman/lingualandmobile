import 'package:flutter/material.dart';
import 'package:lingualandfrontend/screens/mainscreen/self_learning_tab.dart';
import 'home_tab.dart';
import 'chatbot_tab.dart';
import 'games_tab.dart';
import 'self_learning_tab.dart';

class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomeTab(), // Chat history will now persist!
    GamesTab(),
    SelfLearningTab(),
  ];

  final List<String> _titles = [
    "Home",
    "Games",
    "Self Learning",
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]), // Update title dynamically
        backgroundColor: Colors.deepPurple,
      ),
      body: IndexedStack(
        index: _selectedIndex, // Keeps state of each tab
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.videogame_asset), label: "Games"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Self Learning"),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}

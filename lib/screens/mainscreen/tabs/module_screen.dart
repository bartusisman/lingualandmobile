import 'package:flutter/material.dart';

class ModuleScreen extends StatelessWidget {
  final String state;

  const ModuleScreen({required this.state, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Module for $state")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Welcome to the $state module!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true); 
              },
              child: Text("Complete Module"),
            )
          ],
        ),
      ),
    );
  }
}

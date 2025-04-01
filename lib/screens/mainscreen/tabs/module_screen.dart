import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ModuleScreen extends StatelessWidget {
  final String state;

  const ModuleScreen({required this.state, Key? key}) : super(key: key);

Future<void> _completeModule(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('jwt_token');

  if (token == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: No token found")),
    );
    return;
  }

  // 1️⃣ Önce completed olarak işaretle
  final completeResponse = await http.post(
    Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/update-progress"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({"state": state}),
  );

  // 2️⃣ Sonra komşuları aç
  final unlockResponse = await http.post(
    Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/unlock-new-states"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode({"state": state}),
  );

  // 3️⃣ İkisinde de başarılıysa çık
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
      appBar: AppBar(title: Text("Module for $state")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Welcome to the $state module!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _completeModule(context),
              child: Text("Complete Module"),
            )
          ],
        ),
      ),
    );
  }
}

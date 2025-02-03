import 'package:flutter/material.dart';
import 'screens/login/login_page.dart';  // Import your login page
import 'screens/register/register_page.dart';  // Import your register page
import 'screens/mainscreen/main_page.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Hide debug banner
      title: 'LinguaLand',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',  // Set the initial route
      routes: {
        '/': (context) => LoginPage(), // Default screen
        '/register': (context) => RegisterPage(), // Navigate to register page
        '/main': (context) => MainPage(),

      },
    );
  }
}

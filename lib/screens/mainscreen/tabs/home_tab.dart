import 'package:flutter/material.dart';
import '../../../services/user_service.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({Key? key}) : super(key: key);

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String moduleName = "Loading...";
  int userScore = 0;
  final UserService _userService =
      UserService(); // Create an instance of UserService

  @override
  void initState() {
    super.initState();
    fetchModuleName();
  }

  Future<void> fetchModuleName() async {
    String? module =
        await _userService.getCurrentModule(); // Use the UserService instance
    int? score = await _userService.getUserPoints();
    setState(() {
      moduleName = module ?? "Error loading module";
      userScore = score ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Home Tab',
            style: TextStyle(fontSize: 24),
          ),
          const SizedBox(height: 10),
          Text(
            "Current Module: $moduleName", // Dynamically updates module name
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 10),
          Text(
            "Current Score: $userScore",
            // Dynamically updates module name
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w300),
          ),
        ],
      ),
    );
  }
}

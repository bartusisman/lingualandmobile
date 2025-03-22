import 'package:flutter/material.dart';
import '../../../services/user_service.dart';
import '../../../components/map_preview_card.dart';
import '../../../components/welcome_header.dart';
import '../../../components/score_card.dart';
import '../tabs/map_tab.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({Key? key}) : super(key: key);

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String moduleName = "Loading...";
  int userScore = 0;
  int unlockedStatesCount = 0;
  String lastUnlockedState = "None";
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    fetchModuleName();
    fetchMapData();
  }

  Future<void> fetchModuleName() async {
    String? module = await _userService.getCurrentModule();
    int? score = await _userService.getUserPoints();
    setState(() {
      moduleName = module ?? "Error loading module";
      userScore = score ?? 0;
    });
  }

  Future<void> fetchMapData() async {
    // TODO: Implement actual map data fetching
    setState(() {
      unlockedStatesCount = 3; // Placeholder
      lastUnlockedState = "California"; // Placeholder
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with solid purple background
          WelcomeHeader(currentModule: moduleName),

          // Background color for the rest of the page
          Container(
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score card
                ScoreCard(score: userScore),

                const SizedBox(height: 24),

                // Your Progress section
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    "Your Progress",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Map preview card
                MapPreviewCard(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MapTab(),
                      ),
                    );
                  },
                  unlockedStatesCount: unlockedStatesCount,
                  lastUnlockedState: lastUnlockedState,
                ),

                // Add extra padding at the bottom for scrolling
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

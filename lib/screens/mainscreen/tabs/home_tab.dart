import 'package:flutter/material.dart';
import '../../../services/user_service.dart';
import '../../../components/map_preview_card.dart';
import '../../../components/welcome_header.dart';
import '../../../components/score_card.dart';
import '../tabs/map_tab.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({Key? key}) : super(key: key);

  @override
  State<HomeTab> createState() => HomeTabState();
}

class HomeTabState extends State<HomeTab> {
  // ───────────────────────── State ─────────────────────────
  String moduleName = "Loading...";
  int userScore = 0;
  int unlockedStatesCount = 0;
  String lastUnlockedState = "None";

  final UserService _userService = UserService();

  // ──────────────────── Refresh logic ─────────────────────
  void refreshData() {
    print("refresh data is called");
    fetchModuleName();
    fetchMapData();
  }

  // ───────────────────── Lifecycle ────────────────────────
  @override
  void initState() {
    super.initState();
    refreshData();
  }

  // ────────────────────── Fetchers ────────────────────────
  Future<void> fetchModuleName() async {
    final module = await _userService.getCurrentModule();
    final score  = await _userService.getUserPoints();
    setState(() {
      moduleName = module ?? "Error loading module";
      userScore  = score  ?? 0;
    });
  }

  Future<void> fetchMapData() async {
    // TODO: Replace placeholders with real service calls.
    setState(() {
      unlockedStatesCount = 3;
      lastUnlockedState   = "California";
    });
  }

  // ─────────────────────── UI ─────────────────────────────
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          WelcomeHeader(currentModule: moduleName),

          // Main body
          Container(
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScoreCard(score: userScore),
                const SizedBox(height: 24),

                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    "Your Progress",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),

                MapPreviewCard(
                  unlockedStatesCount: unlockedStatesCount,
                  lastUnlockedState: lastUnlockedState,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapTab()),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

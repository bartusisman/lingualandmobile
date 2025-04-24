import 'package:flutter/material.dart';
import 'tabs/home_tab.dart';
import 'tabs/self_learning_tab.dart';
import 'tabs/chatbot_tab.dart';
import '../../services/user_service.dart';
import '../../services/auth_service.dart';
import '../../components/navigation_bar.dart';
import '../parent_dashboard/parent_dashboard_screen.dart';
import '../settings/settings_screen.dart';

class MainPage extends StatefulWidget {
  final int initialIndex;
  const MainPage({Key? key, this.initialIndex = 1}) : super(key: key); // 1 ⇒ Home

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // ───────────── Tabs & navigation ─────────────
  final GlobalKey<HomeTabState> _homeTabKey = GlobalKey<HomeTabState>();
  late final List<Widget> _pages;
  int _selectedIndex = 0;

  // ───────────── User / theme state ────────────
  bool _isDarkMode  = false;
  String _username  = "Loading...";
  String _userEmail = "Loading...";
  String _userLevel = "Beginner";
  String _userType  = "child";
  int    _userAge   = 0;
  int    _userPoints= 0;
  bool   _isLoading = true;

  final UserService _userService = UserService();
  final AuthService _authService = AuthService();

  final List<String> _titles = [
    "AI Assistant",
    "Home",
    "Self Learning",
  ];

  // ─────────────────── Lifecycle ───────────────────
  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;

    _pages = [
      const ChatbotTab(),
      HomeTab(key: _homeTabKey),   // ← attach GlobalKey here
      const SelfLearningTab(),
    ];

    _loadUserData();
  }

  // ──────────────────── Data load ────────────────────
  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      final userData = await _userService.getUserProfile();

      if (userData != null && !userData.containsKey('error')) {
        setState(() {
          _username   = userData['username'] ?? "User";
          _userEmail  = userData['email'] ?? "No email";
          _userLevel  = userData['level'] ?? "Beginner";
          _userAge    = userData['age'] ?? 0;
          _userPoints = userData['points'] ?? 0;
          _userType   = userData['user_type'] ?? "child";
          _isLoading  = false;
        });
      } else {
        setState(() {
          _username  = "User";
          _userEmail = "No email";
          _isLoading = false;
        });

        if (userData != null && userData.containsKey('error')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${userData['error']}'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ────────────── Navigation tap ───────────────
  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);

    if (index == 1) {                        // Home tab index
      print("Home tab refresh is called.");
      _homeTabKey.currentState?.refreshData();
    }
  }

  // ──────────────── Misc UI helpers ────────────────
  void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);

  Future<void> _logout() async {
    try {
      await _authService.logout();
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ─────────────────────── UI ───────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Colors.deepPurple,
        actions: [
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _isLoading
                ? const CircularProgressIndicator(strokeWidth: 2)
                : GestureDetector(
              onTap: _showProfileDialog,
              child: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.deepPurple),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(_username),
              accountEmail: Text(_userEmail),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  _username.isNotEmpty
                      ? _username.substring(0, 1).toUpperCase()
                      : "U",
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              decoration: const BoxDecoration(
                color: Colors.deepPurple,
              ),
              otherAccountsPictures: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _userLevel,
                    style: const TextStyle(
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: _selectedIndex == 0,
              onTap: () {
                _onItemTapped(0);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
            if (_userType != 'child') ...[
              ListTile(
                leading: const Icon(Icons.family_restroom),
                title: const Text('Parent Dashboard'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ParentDashboardPage(),
                    ),
                  );
                },
              ),
            ],

            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: CustomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  // ───────────────── Drawer & dialogs ────────────────
  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(_username),
            accountEmail: Text(_userEmail),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _username.isNotEmpty ? _username.substring(0, 1).toUpperCase() : "U",
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
            ),
            decoration: const BoxDecoration(color: Colors.deepPurple),
            otherAccountsPictures: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Text(_userLevel,
                    style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
          _drawerItem(Icons.home,  "Home",          0),
          _drawerItem(Icons.videogame_asset, "Games",         1),
          _drawerItem(Icons.book,  "Self Learning", 2),
          _drawerItem(Icons.chat,  "AI Assistant",  3),
          _drawerItem(Icons.map,   "Language Map",  4),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          if (_userType != 'child')
            ListTile(
              leading: const Icon(Icons.family_restroom),
              title: const Text('Parent Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentDashboardPage()));
              },
            ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: const Text('Logout'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String label, int index) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: _selectedIndex == index,
      onTap: () {
        _onItemTapped(index);
        Navigator.pop(context);
      },
    );
  }

  void _showProfileDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Profile'),
        content: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.deepPurple.shade100,
              child: Text(
                _username.isNotEmpty ? _username[0].toUpperCase() : "U",
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
            ),
            const SizedBox(height: 16),
            Text(_username, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Age: $_userAge", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            Text("Parent Email: $_userEmail", style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _tag("Level: $_userLevel", Colors.deepPurple.shade100, Colors.deepPurple),
                const SizedBox(width: 8),
                _tag("Points: $_userPoints", Colors.amber.shade100, Colors.amber),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Edit Profile')),
        ],
      ),
    );
  }

  Widget _tag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
    );
  }
}

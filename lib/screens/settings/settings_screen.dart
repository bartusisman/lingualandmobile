import 'package:flutter/material.dart';
import '../../services/parent_service.dart';
import '../../services/user_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ParentService _parentService = ParentService();
  final UserService _userService = UserService();

  List<Map<String, dynamic>> _incomingRequests = [];
  String _userType = "loading";
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final userData = await _userService.getUserProfile();
    final type = userData?['user_type'] ?? 'unknown';

    if (type == "child") {
      final requests = await _parentService.getPendingRequestsAsChild();
      setState(() {
        _incomingRequests = requests ?? [];
      });
    }

    setState(() {
      _userType = type;
      _isLoading = false;
    });
  }

  Future<void> _approveRequest(String parentName) async {
    setState(() => _isLoading = true);

    try {
      await _parentService.approveRequestAsChild(parentName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Approved $parentName’s request')),
      );
      await _loadData(); // Refresh list
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error approving request: $e')),
      );
    }

    setState(() => _isLoading = false);
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.person_add, color: Colors.deepPurple),
        title: Text("Parent: ${request['parent']}"),
        subtitle: const Text("Wants to monitor your progress"),
        trailing: ElevatedButton(
          onPressed: () => _approveRequest(request['parent']),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
          ),
          child: const Text("Accept"),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.deepPurple,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            if (_userType == "child") ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Incoming Parent Requests",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (_incomingRequests.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("No pending requests."),
                )
              else
                ..._incomingRequests.map(_buildRequestCard).toList(),
            ] else
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text("No child-specific settings available."),
              ),
          ],
        ),
      ),
    );
  }
}

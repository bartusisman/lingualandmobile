import 'package:flutter/material.dart';
import '../../services/parent_service.dart';

class ParentDashboardPage extends StatefulWidget {
  const ParentDashboardPage({Key? key}) : super(key: key);

  @override
  _ParentDashboardPageState createState() => _ParentDashboardPageState();
}

class _ParentDashboardPageState extends State<ParentDashboardPage> {
  final ParentService _parentService = ParentService();

  final TextEditingController _childNameController = TextEditingController();

  List<Map<String, dynamic>> _monitoredChildren = [];
  List<Map<String, dynamic>> _sentRequests = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    final children = await _parentService.getChildrenUnderMonitoring();
    final requests = await _parentService.getRequestsByParent();

    setState(() {
      _monitoredChildren = children ?? [];
      _sentRequests = requests ?? [];
      _isLoading = false;
    });
  }

  Future<void> _sendRequest() async {
    final childName = _childNameController.text.trim();
    if (childName.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      await _parentService.sendParenthoodRequest(childName);
      _childNameController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request sent successfully")),
      );
      await _loadDashboardData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to send request: $e")),
      );
    }

    setState(() => _isLoading = false);
  }

  Widget _buildMonitoredChildCard(Map<String, dynamic> child) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.child_care, color: Colors.deepPurple),
        title: Text(child['child'] ?? 'Unknown'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Age: ${child['child_age']}"),
            Text("Level: ${child['child_language_level']}"),
            Text("Module: ${child['child_current_module']}"),
            Text("Points: ${child['child_points']}"),
          ],
        ),
      ),
    );
  }

  Widget _buildSentRequestCard(Map<String, dynamic> request) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.pending_actions),
        title: Text("To: ${request['child']}"),
        subtitle: Text("Status: ${request['status']}"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Parent Dashboard"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: ListView(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Send Parenthood Request",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _childNameController,
                      decoration: const InputDecoration(
                        labelText: 'Child Username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _sendRequest,
                    child: const Text("Send"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Children Under Monitoring",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ..._monitoredChildren
                .map(_buildMonitoredChildCard)
                .toList(),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Sent Parenthood Requests",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ..._sentRequests.map(_buildSentRequestCard).toList(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _childNameController.dispose();
    super.dispose();
  }
}

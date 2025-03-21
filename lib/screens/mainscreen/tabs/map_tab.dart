import 'package:flutter/material.dart';
import '../../../services/map_service.dart';

class MapTab extends StatefulWidget {
  const MapTab({Key? key}) : super(key: key);

  @override
  _MapTabState createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  List<String> unlockedStates = [];
  String _selectedState = "None";
  final MapService _mapService = MapService();
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchUnlockedStates();
  }

  void _fetchUnlockedStates() async {
    try {
      List<String> states = await _mapService.getUnlockedStates();
      setState(() {
        unlockedStates = states;
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      print("Error fetching states: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Language Map")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // Yüklenme animasyonu
          : _hasError
              ? const Center(
                  child: Text(
                    "Error loading map data",
                    style: TextStyle(color: Colors.red, fontSize: 18),
                  ),
                ) // Hata mesajı
              : Column(
                  children: [
                    const SizedBox(height: 10),
                    const Text(
                      "Unlocked States",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: unlockedStates.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(unlockedStates[index]),
                            onTap: () {
                              setState(() {
                                _selectedState = unlockedStates[index];
                              });
                              print("Selected State: ${unlockedStates[index]}");
                            },
                          );
                        },
                      ),
                    ),
                    Text(
                      "Selected State: $_selectedState",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
    );
  }
}

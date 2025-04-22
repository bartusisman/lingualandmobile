import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geojson/geojson.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


import '../../../services/map_service.dart';
import 'module_screen.dart';


class MapTab extends StatefulWidget {
  const MapTab({Key? key}) : super(key: key);

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {

  List<String> unlockedStates = [];
  List<String> completedStates = [];


  String _selectedState = "None";

  bool _isLoading = true;
  bool _hasError = false;

  final MapService _mapService = MapService();


  final List<Polygon> _statePolygons = [];

  
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _syncAndFetchStates();


  }

  Future<void> _syncAndFetchStates() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');

    // Önce backend'den temizletiyoruz
    await http.post(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/fix-unlocks"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    // Sonra gerçek verileri çekiyoruz
    await _fetchUnlockedStates();
  } catch (e) {
    print("❌ Sync or fetch error: $e");
    setState(() {
      _isLoading = false;
      _hasError = true;
    });
  }
}




  Future<void> _fetchUnlockedStates() async {
  try {
    final result = await _mapService.getFixedUnlockedStates();

    unlockedStates = result["unlocked"]!;
    completedStates = result["completed"]!;

    // Sadece ilk açıldığında, California zaten tamamlandıysa bile harita sade gelsin diye
    if (unlockedStates.isEmpty && completedStates.isEmpty) {
      unlockedStates = ["California"];
      print("✅ California fallback ile unlocklandı.");
    }

    await _loadAllStateGeojson();

    setState(() {
      _isLoading = false;
      _hasError = false;
    });
  } catch (e) {
    print("❌ Error fetching states: $e");
    setState(() {
      _isLoading = false;
      _hasError = true;
    });
  }
}


  Future<void> _resetUserProgress() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('jwt_token');

    final response = await http.post(
      Uri.parse("https://lingualandbackend-development.up.railway.app/vocabulary/reset-progress"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    print("🔄 Status Code: ${response.statusCode}");
    print("📦 Body: ${response.body}");

    if (response.statusCode == 200) {
      print("✅ Progress reset");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Progress reset!")),
      );

      await _syncAndFetchStates();
    } else {
      print("❌ Reset failed (unexpected response)");
    }
  } catch (e) {
    print("❌ Reset error: $e");
  }
}




  Future<void> _loadAllStateGeojson() async {

    final stateFiles = [
      'alabama.geojson',
      'alaska.geojson',
      'arizona.geojson',
      'arkansas.geojson',
      'california.geojson',
      'colorado.geojson',
      'connecticut.geojson',
      'delaware.geojson',
      'florida.geojson',
      'georgia.geojson',
      'hawaii.geojson',
      'idaho.geojson',
      'illinois.geojson',
      'indiana.geojson',
      'iowa.geojson',
      'kansas.geojson',
      'kentucky.geojson',
      'louisiana.geojson',
      'maine.geojson',
      'maryland.geojson',
      'massachusetts.geojson',
      'michigan.geojson',
      'minnesota.geojson',
      'mississippi.geojson',
      'missouri.geojson',
      'montana.geojson',
      'nebraska.geojson',
      'nevada.geojson',
      'new_hampshire.geojson',
      'new_jersey.geojson',
      'new_mexico.geojson',
      'new_york.geojson',
      'north_carolina.geojson',
      'north_dakota.geojson',
      'ohio.geojson',
      'oklahoma.geojson',
      'oregon.geojson',
      'pennsylvania.geojson',
      'rhode_island.geojson',
      'south_carolina.geojson',
      'south_dakota.geojson',
      'tennessee.geojson',
      'texas.geojson',
      'utah.geojson',
      'vermont.geojson',
      'virginia.geojson',
      'washington.geojson',
      'west_virginia.geojson',
      'wisconsin.geojson',
      'wyoming.geojson',
      
    ];

    _statePolygons.clear();

    for (String fileName in stateFiles) {
      await _parseOneGeojson(fileName);
    }
  }



  Future<void> _parseOneGeojson(String fileName) async {
    try {
      final filePath = 'assets/geojson/$fileName';
      final geojsonStr = await rootBundle.loadString(filePath);

      final Map<String, dynamic> geoJsonData = json.decode(geojsonStr);

      if (!geoJsonData.containsKey("features") ||
          geoJsonData["features"] == null ||
          !(geoJsonData["features"] is List)) {
        print("❌ Hata: GeoJSON dosyasında 'features' alanı eksik veya yanlış formatta! ($fileName)");
        return;
      }

      final geo = GeoJson();
      await geo.parse(geojsonStr, nameProperty: "name");

      final baseName = fileName.replaceAll('.geojson', '');
      final fullStateName = _convertFileNameToFullName(baseName);

      bool foundPolygons = false;

      // Polygon & MultiPolygon destekleniyor
      for (final feature in geo.features) {
        if (feature.geometry is GeoJsonPolygon) {
          final poly = feature.geometry as GeoJsonPolygon;
          for (var series in poly.geoSeries) {
            if (series.geoPoints.isEmpty) {
              print("⚠️ Uyarı: $fileName içinde poligon noktası bulunamadı!");
              continue;
            }
            _addPolygonToMap(
              series.geoPoints.map((p) => LatLng(p.latitude, p.longitude)).toList(),
              fullStateName,
            );
            foundPolygons = true;
          }
        } else if (feature.geometry is GeoJsonMultiPolygon) {
          final multiPoly = feature.geometry as GeoJsonMultiPolygon;
          for (var poly in multiPoly.polygons) {
            for (var series in poly.geoSeries) {
              if (series.geoPoints.isEmpty) {
                print("⚠️ Uyarı: $fileName içinde MultiPolygon noktası bulunamadı!");
                continue;
              }
              _addPolygonToMap(
                series.geoPoints.map((p) => LatLng(p.latitude, p.longitude)).toList(),
                fullStateName,
              );
              foundPolygons = true;
            }
          }
        }
      }

      if (!foundPolygons) {
        print("⚠️ Uyarı: $fileName için poligon bulunamadı!");
      }

      geo.dispose();
    } catch (e) {
      print("❌ GeoJSON parse hatası ($fileName): $e");
    }
  }

  void _addPolygonToMap(List<LatLng> points, String stateName) {
  final isUnlocked = unlockedStates.contains(stateName);

  final polygon = Polygon(
    points: points,
    label: stateName,
    color: isUnlocked
        ? Colors.green.withOpacity(0.9)  
        : Colors.grey.withOpacity(0.8),  
    borderColor: Colors.black,
    borderStrokeWidth: 1.5,
    isFilled: true,
  );

  _statePolygons.add(polygon);
}

  String _convertFileNameToFullName(String baseName) {
    final parts = baseName.split(RegExp(r'[-_]'));
    final capitalized = parts
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
    return capitalized;
  }


  bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int i = 0; i < polygon.length; i++) {
      int j = (i + 1) % polygon.length;
      if (rayCastIntersect(point, polygon[i], polygon[j])) {
        intersectCount++;
      }
    }
    return (intersectCount % 2) == 1; 
  }

  bool rayCastIntersect(LatLng point, LatLng vertA, LatLng vertB) {
    double aY = vertA.latitude;
    double bY = vertB.latitude;
    double aX = vertA.longitude;
    double bX = vertB.longitude;
    double pY = point.latitude;
    double pX = point.longitude;

  
    if ((aY > pY && bY > pY) || (aY < pY && bY < pY)) {
      return false;
    }

    if (aY == bY) {
      return false;
    }
    double xIntersect = (pY - aY) * (bX - aX) / (bY - aY) + aX;
    return pX < xIntersect;
  }

  void _onStateTap(String tappedState) async {
  if (!unlockedStates.contains(tappedState) && !completedStates.contains(tappedState)) {
    print("⛔️ Bu eyalet kilitli: $tappedState");
    return;
  }

  print("✅ Tıklanan eyalet: $tappedState");

  setState(() {
    _selectedState = tappedState;
  });

  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ModuleScreen(state: tappedState),
    ),
  );

  // Eğer modül tamamlandıysa tekrar unlock & complete verilerini çek
  if (result == true) {
    try {
      final newStates = await _mapService.getUnlockedStates(tappedState);
      setState(() {
        unlockedStates = newStates["unlocked"]!;
        completedStates = newStates["completed"]!;
      });
      await _loadAllStateGeojson();
      setState(() {});
    } catch (e) {
      print("❌ Error updating unlocked states after tap: $e");
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Language Map (GeoJSON)"),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _resetUserProgress, // 👇 bu fonksiyonu birazdan ekleyeceğiz
              tooltip: "Reset Progress",
            ),
          ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
              ? const Center(
                  child: Text(
                    "Error loading map data",
                    style: TextStyle(color: Colors.red, fontSize: 18),
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "Unlocked States: ${unlockedStates.join(', ')}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: FlutterMap(
                        mapController: _mapController, 
                        options: MapOptions(
                          center: LatLng(39.8, -98.6), 
                          zoom: 3.5,
                          interactiveFlags: InteractiveFlag.pinchZoom | InteractiveFlag.drag | InteractiveFlag.doubleTapZoom,  
                          maxZoom: 7.0, 
                          minZoom: 2.5, 

                          maxBounds: LatLngBounds(
                            LatLng(19.0, -130.0),
                            LatLng(53.0, -60.0),  
                          ),
                          
                          onTap: (tapPosition, latLng) {
                           
                            String tappedState = "None";
                            for (var poly in _statePolygons) {
                              if (isPointInPolygon(latLng, poly.points)) {
                                tappedState = poly.label ?? "Unknown";
                                break;
                              }
                            }
                            if (tappedState != "None") {
                              _onStateTap(tappedState);
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_nolabels/{z}/{x}/{y}{r}.png',
                            subdomains: ['a', 'b', 'c', 'd'],
                          ),

                          
                          PolygonLayer(
                            polygons: _statePolygons.map((polygon) {
                              final label = polygon.label ?? "";

                              final color = completedStates.contains(label)
                                ? Colors.blue.withOpacity(0.9) // tamamlanmış
                                : unlockedStates.contains(label)
                                  ? Colors.green.withOpacity(0.9) // açık ama tamamlanmamış
                                  : Colors.grey.withOpacity(0.6); // kilitli

                              return Polygon(    
                                points: polygon.points,
                                label: label,
                                color: color,
                                borderColor: Colors.black,
                                borderStrokeWidth: 1.5,
                                isFilled: true,
                              );  
                            }).toList(),
                            polygonCulling: false,  
                          ),

                        
                        ],
                      ),
                    ),
                    if (_selectedState != "None")
                      Container(
                        height: 50,
                        color: Colors.blueGrey[50],
                        alignment: Alignment.center,
                        child: Text(
                          "Selected State: $_selectedState",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
    );
  }
}

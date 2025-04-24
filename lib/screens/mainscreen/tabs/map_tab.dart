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
  /// ───────────────────────── State fields ─────────────────────────
  final MapService _mapService = MapService();
  final MapController _mapController = MapController();

  final List<Polygon> _statePolygons = [];

  List<String> unlockedStates = [];
  List<String> completedStates = [];

  String _selectedState = 'None';

  bool _isLoading = true;
  bool _hasError  = false;

  /// Lat/lon box that contains the whole US (incl. AK & HI). You can
  /// tighten it if you only need the Lower 48.
  static final LatLngBounds _usaBounds = LatLngBounds(
    LatLng(18.0, -170.0),
    LatLng(72.0,  -60.0),
  );


  /// ───────────────────────── Lifecycle ─────────────────────────
  @override
  void initState() {
    super.initState();
    _syncAndFetchStates();

    

    // After the first frame: zoom so that the USA fits.
    WidgetsBinding.instance.addPostFrameCallback((_) => _fitUsa());
  }

  /// ───────────────────────── Data fetch helpers ─────────────────────────
  Future<void> _syncAndFetchStates() async {
    try {
      final prefs  = await SharedPreferences.getInstance();
      final token  = prefs.getString('jwt_token');

      // First: let the backend clean up unlocks
      await http.post(
        Uri.parse(
          'https://lingualandbackend-development.up.railway.app/vocabulary/fix-unlocks',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      await _fetchUnlockedStates();
    } catch (e) {
      debugPrint('❌ Sync/fetch error: $e');
      setState(() {
        _hasError  = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUnlockedStates() async {
    try {
      final result = await _mapService.getFixedUnlockedStates();

      unlockedStates  = result['unlocked']!;
      completedStates = result['completed']!;

      if (unlockedStates.isEmpty && completedStates.isEmpty) {
        unlockedStates = ['California']; // fallback for first launch
      }

      await _loadAllStateGeojson(); // also rebuilds polygons
      _fitUsa();                    // keep whole map in view

      setState(() {
        _isLoading = false;
        _hasError  = false;
      });
    } catch (e) {
      debugPrint('❌ Error fetching states: $e');
      setState(() {
        _hasError  = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _resetUserProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      final res = await http.post(
        Uri.parse(
          'https://lingualandbackend-development.up.railway.app/vocabulary/reset-progress',
        ),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Progress reset!')),
        );
        await _syncAndFetchStates();
      }
    } catch (e) {
      debugPrint('❌ Reset error: $e');
    }
  }

  /// ───────────────────────── GeoJSON parsing ─────────────────────────
  Future<void> _loadAllStateGeojson() async {
    const stateFiles = [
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

    for (final file in stateFiles) {
      await _parseOneGeojson(file);
    }
    setState(() {}); // rebuild map with new polygons
  }

  Future<void> _parseOneGeojson(String fileName) async {
    try {
      final geojsonStr =
      await rootBundle.loadString('assets/geojson/$fileName');
      final geo = GeoJson();
      await geo.parse(geojsonStr, nameProperty: 'name');

      final fullName = _convertFileNameToFullName(
        fileName.replaceAll('.geojson', ''),
      );

      for (final feature in geo.features) {
        if (feature.geometry is GeoJsonPolygon) {
          for (final series in (feature.geometry as GeoJsonPolygon).geoSeries) {
            _addPolygonToMap(
              series.geoPoints
                  .map((p) => LatLng(p.latitude, p.longitude))
                  .toList(),
              fullName,
            );
          }
        } else if (feature.geometry is GeoJsonMultiPolygon) {
          for (final poly
          in (feature.geometry as GeoJsonMultiPolygon).polygons) {
            for (final series in poly.geoSeries) {
              _addPolygonToMap(
                series.geoPoints
                    .map((p) => LatLng(p.latitude, p.longitude))
                    .toList(),
                fullName,
              );
            }
          }
        }
      }
      geo.dispose();
    } catch (e) {
      debugPrint('❌ GeoJSON parse error ($fileName): $e');
    }
  }

  void _addPolygonToMap(List<LatLng> pts, String stateName) {
    _statePolygons.add(
      Polygon(
        points: pts,
        label: stateName,
        color: Colors.transparent, // real colours applied later
        borderColor: Colors.black,
        borderStrokeWidth: 1.5,
        isFilled: true,
      ),
    );
  }

  /// ───────────────────────── Geometry helpers ─────────────────────────
  bool _isPointInPolygon(LatLng p, List<LatLng> poly) {
    int intersect = 0;
    for (var i = 0; i < poly.length; i++) {
      final j = (i + 1) % poly.length;
      if (_rayCastIntersect(p, poly[i], poly[j])) intersect++;
    }
    return intersect.isOdd;
  }

  bool _rayCastIntersect(LatLng p, LatLng a, LatLng b) {
    if ((a.latitude > p.latitude && b.latitude > p.latitude) ||
        (a.latitude < p.latitude && b.latitude < p.latitude) ||
        a.latitude == b.latitude) return false;

    final xIntersect = (p.latitude - a.latitude) * (b.longitude - a.longitude) /
        (b.latitude - a.latitude) +
        a.longitude;
    return p.longitude < xIntersect;
  }

  String _convertFileNameToFullName(String base) => base
      .split(RegExp(r'[-_]'))
      .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
      .join(' ');

  /// ───────────────────────── UI helpers ─────────────────────────
  void _fitUsa({int retry = 0}) {
  try {
    _mapController.fitBounds(
      _usaBounds,
      options: const FitBoundsOptions(padding: EdgeInsets.all(12)),
    );
    debugPrint('✅ fitBounds çağrıldı!');
  } catch (e) {
    debugPrint('❌ MapController henüz hazır değil (deneme: $retry): $e');

    if (retry < 10) {
      // Max 10 defa dene, her 100ms'de bir
      Future.delayed(const Duration(milliseconds: 100), () {
        _fitUsa(retry: retry + 1);
      });
    } else {
      debugPrint('⛔ fitBounds çağrısı 10 kez denendi ama controller hâlâ hazır değil.');
    }
  }
}




  void _onStateTap(String name) async {
    if (!unlockedStates.contains(name) && !completedStates.contains(name)) {
      debugPrint('⛔️ State locked: $name');
      return;
    }

    setState(() => _selectedState = name);

    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ModuleScreen(state: name)),
    );

    if (completed == true) {
      final res = await _mapService.getUnlockedStates(name);
      unlockedStates  = res['unlocked']!;
      completedStates = res['completed']!;
      await _loadAllStateGeojson();
      _fitUsa();
    }
  }

  /// ───────────────────────── Widget tree ─────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return const Center(child: Text('Error loading map'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetUserProgress,
            tooltip: 'Reset Progress',
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 6),
          _buildUnlockedHeader(),
          const SizedBox(height: 4),
          Expanded(child: _buildMap()),
          if (_selectedState != 'None')
            Container(
              height: 50,
              alignment: Alignment.center,
              color: Colors.blueGrey[50],
              child: Text(
                'Selected State: $_selectedState',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUnlockedHeader() {
    if (unlockedStates.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: -4,
        children: unlockedStates
            .map(
              (s) => Chip(
            label: Text(
              s,
              style: const TextStyle(fontSize: 13),
            ),
            backgroundColor: Colors.green.shade100,
          ),
        )
            .toList(),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        interactiveFlags: InteractiveFlag.pinchZoom |
        InteractiveFlag.drag |
        InteractiveFlag.doubleTapZoom,
        maxZoom: 7,
        minZoom: 2.5,
        onTap: (tapPos, latLng) {
          for (final poly in _statePolygons) {
            if (_isPointInPolygon(latLng, poly.points)) {
              _onStateTap(poly.label ?? 'Unknown');
              break;
            }
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate:
          'https://{s}.basemaps.cartocdn.com/light_nolabels/{z}/{x}/{y}{r}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
        ),
        PolygonLayer(
          polygonCulling: false,
          polygons: _statePolygons.map((poly) {
            final name = poly.label ?? '';
            final color = completedStates.contains(name)
                ? Colors.blue.withOpacity(0.9)
                : unlockedStates.contains(name)
                ? Colors.green.withOpacity(0.9)
                : Colors.grey.withOpacity(0.6);
            return Polygon(
              points: poly.points,
              label: name,
              color: color,
              borderColor: Colors.black,
              borderStrokeWidth: 1.5,
              isFilled: true,
            );
          }).toList(),
        ),
      ],
    );
  }
}

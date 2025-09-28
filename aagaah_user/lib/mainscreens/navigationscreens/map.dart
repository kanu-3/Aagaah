import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? userLocation;
  List<Map<String, dynamic>> safeZones = [];
  bool loading = true;
  Timer? locationTimer;

  @override
  void initState() {
    super.initState();
    fetchInitialData();
    startLocationPolling();
  }

  @override
  void dispose() {
    locationTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchInitialData() async {
    await fetchUserLocation();
    await fetchSafeZones();
    setState(() => loading = false);
  }

  void startLocationPolling() {
    locationTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      await fetchUserLocation();
      updateDistances();
      setState(() {});
    });
  }

  Future<void> fetchUserLocation() async {
    Location location = Location();

    if (!await location.serviceEnabled()) {
      if (!await location.requestService()) return;
    }

    if (await location.requestPermission() != PermissionStatus.granted) return;

    final locData = await location.getLocation();
    userLocation = LatLng(locData.latitude!, locData.longitude!);
  }

  Future<void> fetchSafeZones() async {
    try {
      final response = await http.get(Uri.parse("https://agah-route-api.onrender.com/safe_route"));

      if (response.statusCode == 200 && userLocation != null) {
        final data = jsonDecode(response.body);
        safeZones = [
          {
            "name": data['safe_zone'],
            "lat": data['destination']['lat'],
            "lon": data['destination']['lon'],
            "crowdDensity": "medium",
          }
        ];
        updateDistances();
      }
    } catch (e) {
      print("Error fetching safe zones: $e");
    }
  }

  void updateDistances() {
    if (userLocation == null) return;
    final Distance distance = Distance();
    for (var zone in safeZones) {
      zone['distance'] = distance.as(
        LengthUnit.Kilometer,
        userLocation!,
        LatLng(zone['lat'], zone['lon']),
      );
    }
  }

  Map<String, dynamic>? getNearestZone() {
    if (safeZones.isEmpty || userLocation == null) return null;
    safeZones.sort((a, b) => a['distance'].compareTo(b['distance']));
    return safeZones.first;
  }

  Color getDensityColor(String density) {
    switch (density.toLowerCase()) {
      case "high":
        return Colors.red;
      case "medium":
        return Colors.orange;
      case "low":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void showZoneDetails(Map<String, dynamic> zone) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(zone['name'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Crowd Density: ${zone['crowdDensity'].toUpperCase()}"),
            const SizedBox(height: 10),
            Text("Distance: ${zone['distance'].toStringAsFixed(2)} km"),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Navigate to SafeRouteScreen or show route
                },
                child: const Text("Navigate to Safe Zone"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nearestZone = getNearestZone();

    return Scaffold(
      appBar: AppBar(title: const Text("Safety Map"), backgroundColor: Colors.green),
      body: loading || userLocation == null
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              options: MapOptions(
                center: userLocation,
                zoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userLocation!,
                      child: const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                    ),
                    ...safeZones.map((zone) {
                      final isNearest = zone == nearestZone;
                      return Marker(
                        point: LatLng(zone['lat'], zone['lon']),
                        child: GestureDetector(
                          onTap: () => showZoneDetails(zone),
                          child: Icon(
                            isNearest ? Icons.star : Icons.location_on,
                            color: getDensityColor(zone['crowdDensity']),
                            size: isNearest ? 50 : 40,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                if (nearestZone != null && userLocation != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [
                          userLocation!,
                          LatLng(nearestZone['lat'], nearestZone['lon']),
                        ],
                        strokeWidth: 4.0,
                        color: Colors.blueAccent,
                      ),
                    ],
                  ),
              ],
            ),
    );
  }
}
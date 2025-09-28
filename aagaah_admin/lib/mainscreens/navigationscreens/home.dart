import 'package:aagaah_admin/core/design/buttons.dart';
import 'package:aagaah_admin/mainscreens/navigationscreens/alerts/alert.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _currentLocation = "Fetching location...";

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _currentLocation = "Location services disabled");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _currentLocation = "Permission denied");
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() => _currentLocation = "Permission denied forever");
      return;
    }

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    ).listen((Position position) async {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _currentLocation = "${place.locality}, ${place.administrativeArea}";
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset("assets/images/logo.png", height: 40),
                Row(
                  children: const [
                    Icon(Icons.circle, color: Colors.green, size: 12),
                    SizedBox(width: 5),
                    Text("Live",
                        style: TextStyle(color: Colors.green, fontSize: 14)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ✅ Live Location
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _currentLocation,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            // ✅ Search bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 5,
                      offset: const Offset(0, 3))
                ],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: "Let's explore",
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: Icon(Icons.filter_alt_outlined),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ✅ Feature Icons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                _FeatureIcon(
                    icon: Icons.route, label: "Routes", color: Colors.blue),
                _FeatureIcon(
                    icon: Icons.book, label: "Resources", color: Colors.orange),
                _FeatureIcon(
                    icon: Icons.people,
                    label: "Volunteers",
                    color: Colors.green),
                _FeatureIcon(
                    icon: Icons.notifications,
                    label: "Alerts",
                    color: Colors.red),
              ],
            ),
            const SizedBox(height: 20),

            // ✅ Urgent Actions Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Urgent actions required:",
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  const SizedBox(height: 10),
                  const Text(
                    "Pending SOS Requests\n12 SOS Requests (3 Critical)",
                    style: TextStyle(color: Colors.black),
                  ),
                  const SizedBox(height: 10),
                  RedButton(text: "Take action", onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>Alerts()));
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text("Recent activity:",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),

            _InfoCard(
                title: "Active Alerts: 2",
                subtitle: "2 recent alerts nearby",
                color: Colors.orange.shade100),
            _InfoCard(
                title: "Safe Zone Status",
                subtitle: "6 Zones Active | 2 Overcrowded",
                color: Colors.green.shade100),
            const SizedBox(height: 20),

            _AlertCard(),
            _AlertCard(),
          ],
        ),
      ),
    );
  }
}

class _FeatureIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _FeatureIcon(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 5),
        Text(label),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  const _InfoCard(
      {required this.title, required this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward, color: Colors.white),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 6,
          height: double.infinity,
          color: Colors.orange,
        ),
        title: const Text("Stampede Alert",
            style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text("At Market\nGenerated: now"),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
          onPressed: () {},
          child: const Text("View"),
        ),
      ),
    );
  }
}

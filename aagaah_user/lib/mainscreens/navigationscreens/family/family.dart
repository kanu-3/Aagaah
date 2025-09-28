import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  final List<Map<String, dynamic>> familyMembers = [
    {
      "name": "Dad",
      "phone": "+918004189675", // Replace with actual number for demo
      "address": "20/10, Ghaziabad, Akgec",
      "status": "at risk",
      "location": LatLng(28.6692, 77.4538),
    },
    {
      "name": "Mom",
      "phone": "+918004189675",
      "address": "20/10, Ghaziabad, Akgec",
      "status": "safe",
      "location": LatLng(28.6700, 77.4550),
    },
  ];

  LatLng mapCenter = LatLng(28.6695, 77.4540);

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "safe":
        return Colors.green;
      case "at risk":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "safe":
        return Icons.check_circle;
      case "at risk":
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  Future<void> callMember(String phone) async {
    final Uri callUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not launch dialer")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Find Family"), backgroundColor: Colors.green),
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(center: mapCenter, zoom: 15),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: familyMembers.map((member) {
                    return Marker(
                      point: member['location'],
                      child: Column(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: getStatusColor(member['status']),
                            size: 40,
                          ),
                          Text(member['name'], style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: familyMembers.length,
              itemBuilder: (context, index) {
                final member = familyMembers[index];
                return ListTile(
                  leading: Icon(getStatusIcon(member['status']), color: getStatusColor(member['status'])),
                  title: Text(member['name']),
                  subtitle: Text("Status: ${member['status'].toUpperCase()}"),
                  trailing: ElevatedButton(
                    onPressed: () => callMember(member['phone']),
                    child: const Text("Call"),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
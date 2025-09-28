import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final storage = const FlutterSecureStorage();
  List sosAlerts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchSosAlerts();
  }

  Future<void> fetchSosAlerts() async {
    try {
      final token = await storage.read(key: 'userToken');
      if (token == null || token.isEmpty) return;

      final response = await http.get(
        Uri.parse("https://aagah-zh1e.onrender.com/api/admin/activealerts"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          setState(() {
            sosAlerts = data['data'] ?? [];
            loading = false;
          });
        }
      } else {
        print("Failed to fetch alerts: ${response.statusCode}");
        setState(() => loading = false);
      }
    } catch (e) {
      print("Error fetching alerts: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Emergency Requests", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.red.shade300,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: const [
                _StatCard(title: "Total requests", value: "20", color: Colors.blue),
                _StatCard(title: "Pending requests", value: "14", color: Colors.orange),
                _StatCard(title: "High Alerts", value: "2", color: Colors.red),
                _StatCard(title: "Closed Alerts", value: "3", color: Colors.green),
              ],
            ),
            const SizedBox(height: 4),
            loading
                ? const Center(child: CircularProgressIndicator())
                : sosAlerts.isEmpty
                    ? const Text("No active SOS alerts")
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: sosAlerts.length,
                        itemBuilder: (context, index) {
                          final alert = sosAlerts[index];
                          return _RequestCard(
                            alertType: alert['alertType'] ?? "SOS",
                            location: alert['description'] ?? "Unknown location",
                            time: alert['createdAt'] ?? "Unknown time",
                            borderColor: alert['severity'] == "high" ? Colors.red : Colors.orange,
                          );
                        },
                      ),
            const SizedBox(height: 20),
            const SizedBox(height: 10),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                "Route 1 blocked due to heavy crowd density",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}


class _RequestCard extends StatelessWidget {
  final String alertType;
  final String location;
  final String time;
  final Color? borderColor;

  const _RequestCard({
    required this.alertType,
    required this.location,
    required this.time,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor ?? Colors.transparent, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: Colors.red, size: 16),
                const SizedBox(width: 4),
                Text(
                  alertType,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text("📍 $location", style: const TextStyle(fontSize: 13)),
            Text("🕒 $time", style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(80, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  textStyle: const TextStyle(fontSize: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text("View"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
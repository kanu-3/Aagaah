import 'dart:convert';
import 'package:aagaah_admin/mainscreens/navigationscreens/alerts/closealert.dart';
import 'package:aagaah_admin/mainscreens/navigationscreens/alerts/createalert.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class Alerts extends StatefulWidget {
  const Alerts({super.key});

  @override
  State<Alerts> createState() => _AlertsState();
}

class _AlertsState extends State<Alerts> {
  final storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> activeAlerts = [];
  List<Map<String, dynamic>> pastAlerts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAlerts();
  }

  Future<void> fetchAlerts() async {
    setState(() => isLoading = true);
    try {
      final token = await storage.read(key: 'token');
      if (token == null) return;

      final activeResponse = await http.get(
        Uri.parse("https://aagah-zh1e.onrender.com/api/admin/activealerts"),
        headers: {"Authorization": "Bearer $token"},
      );

      final pastResponse = await http.get(
        Uri.parse("https://aagah-zh1e.onrender.com/api/admin/alerts"),
        headers: {"Authorization": "Bearer $token"},
      );

      final activeData = jsonDecode(activeResponse.body);
      final pastData = jsonDecode(pastResponse.body);

      if (activeResponse.statusCode == 200 && activeData['success'] == true) {
        activeAlerts = List<Map<String, dynamic>>.from(activeData['data'] ?? []);
      }

      if (pastResponse.statusCode == 200 && pastData['success'] == true) {
        pastAlerts = List<Map<String, dynamic>>.from(pastData['data'] ?? []);
      }
    } catch (e) {
      print("Exception in fetchAlerts: $e");
      activeAlerts = [];
      pastAlerts = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Alert Management",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.shade300,
            height: 1,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action Required Section (if any active alerts)
                  if (activeAlerts.isNotEmpty) ...[
                    _buildActionRequiredCard(),
                    const SizedBox(height: 16),
                  ],
                  
                  // Action Buttons
                  _buildActionButton(
                    title: "Create new Alert",
                    color: const Color(0xFFEF4444),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CreateAlert()),
                      ).then((_) => fetchAlerts());
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  _buildActionButton(
                    title: "Close an ongoing Alert",
                    color: const Color(0xFF22C55E),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CloseAlert()),
                      ).then((_) => fetchAlerts());
                    },
                  ),
                  const SizedBox(height: 32),

                  // History Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "History of past alerts :",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // Add view all functionality
                        },
                        child: const Text(
                          "View all",
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFEF4444),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Past Alerts List
                  if (pastAlerts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          "No past alerts",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )
                  else
                    ...pastAlerts.map((alert) => _buildAlertHistoryCard(alert)).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildActionRequiredCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_rounded,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Action required",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Model predicted an alert",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: Colors.white,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertHistoryCard(Map<String, dynamic> alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Map placeholder
          Container(
            width: 80,
            height: 80,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Stack(
              children: [
                // Map background pattern
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.blue.shade50,
                        Colors.blue.shade100,
                      ],
                    ),
                  ),
                ),
                // Alert heat map overlay
                Positioned(
                  left: 15,
                  top: 15,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                // Location pin
                const Positioned(
                  left: 28,
                  top: 20,
                  child: Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
          
          // Alert details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning,
                        color: Colors.red.shade600,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${alert['alertType'].toString().toUpperCase()} Alert",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.grey,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        "At ${alert['location'] != null ? 'Location' : 'Unknown'}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        color: Colors.grey,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      const Text(
                        "Generated : now",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // View button
          Container(
            margin: const EdgeInsets.all(12),
            child: ElevatedButton(
              onPressed: () {
                _showAlertDetails(alert);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade400,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                elevation: 0,
              ),
              child: const Text(
                "View",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

 void _showAlertDetails(Map<String, dynamic> alert) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${alert['alertType'].toString().toUpperCase()} Alert Details",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SelectableText(
  "🆔 Alert ID: ${alert['_id'] ?? 'N/A'}",
  style: const TextStyle(fontWeight: FontWeight.w500),
),

          const SizedBox(height: 8),
          Text("Description: ${alert['description'] ?? 'N/A'}"),
          const SizedBox(height: 8),
          Text("Severity: ${alert['severity'].toString().toUpperCase()}"),
          const SizedBox(height: 8),
          Text("Crowd: ${alert['crowdDensity'].toString().toUpperCase()}"),
          const SizedBox(height: 8),
          Text("Resource: ${alert['resourceRequired'] ?? 'N/A'}"),
          const SizedBox(height: 8),
          Text("Location: Lat ${alert['location']['coordinates'][1]}, Lon ${alert['location']['coordinates'][0]}"),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ),
        ],
      ),
    ),
  );
}}
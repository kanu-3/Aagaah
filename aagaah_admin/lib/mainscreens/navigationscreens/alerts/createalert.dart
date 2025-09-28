import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:location/location.dart';

class CreateAlert extends StatefulWidget {
  const CreateAlert({super.key});

  @override
  State<CreateAlert> createState() => _CreateAlertState();
}

class _CreateAlertState extends State<CreateAlert> {
  final descriptionController = TextEditingController();
  final resourceController = TextEditingController();
  final storage = const FlutterSecureStorage();

  String alertType = "fire";
  String severity = "low";
  String crowdDensity = "low";
  bool isLoading = false;

  Future<void> createAlert() async {
    setState(() => isLoading = true);
    try {
      final token = await storage.read(key: 'token');
      if (token == null || token.isEmpty) throw "Token missing";

      Location location = Location();
      if (!await location.serviceEnabled()) {
        if (!await location.requestService()) throw "Location service disabled";
      }
      if (await location.requestPermission() != PermissionStatus.granted) {
        throw "Location permission denied";
      }

      final locData = await location.getLocation();
      if (locData.latitude == null || locData.longitude == null) throw "Location unavailable";

      final payload = {
        "alertType": alertType,
        "description": descriptionController.text,
        "crowdDensity": crowdDensity,
        "severity": severity,
        "resourceRequired": resourceController.text,
        "location": {
          "type": "Point",
          "coordinates": [locData.longitude, locData.latitude]
        }
      };

      final response = await http.post(
        Uri.parse("https://aagah-zh1e.onrender.com/api/admin/sendalert"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        _showSnackBar("✅ Alert created and sent to users", isError: false);
        descriptionController.clear();
        resourceController.clear();
      } else {
        throw data['message'] ?? "Failed to create alert";
      }
    } catch (e) {
      _showSnackBar("Error: $e", isError: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Create Alert",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              _buildHeaderSection(),
              const SizedBox(height: 24),

              // Alert Details Card
              _buildAlertDetailsCard(),
              const SizedBox(height: 20),

              // Configuration Card
              _buildConfigurationCard(),
              const SizedBox(height: 32),

              // Create Button
              _buildCreateButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.red.shade50, Colors.red.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.add_alert_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Emergency Alert",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Create and broadcast alert to users",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertDetailsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Colors.red.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  "Alert Details",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildTextField(
              "Description",
              descriptionController,
              Icons.description_rounded,
              "Describe the emergency situation...",
            ),
            const SizedBox(height: 16),
            _buildTextField(
              "Resource Required",
              resourceController,
              Icons.emergency_rounded,
              "Required resources (ambulance, fire truck, etc.)",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.tune_rounded,
                  color: Colors.red.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  "Alert Configuration",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDropdown(
              "Alert Type",
              alertType,
              ["fire", "flood", "stampede", "sos"],
              Icons.category_rounded,
              (val) => setState(() => alertType = val!),
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              "Severity Level",
              severity,
              ["low", "medium", "high"],
              Icons.priority_high_rounded,
              (val) => setState(() => severity = val!),
            ),
            const SizedBox(height: 16),
            _buildDropdown(
              "Crowd Density",
              crowdDensity,
              ["low", "medium", "high", "very_high"],
              Icons.groups_rounded,
              (val) => setState(() => crowdDensity = val!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : createAlert,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.send_rounded, size: 20),
        label: Text(
          isLoading ? "Creating Alert..." : "Create & Send Alert",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.red.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: label == "Description" ? 3 : 1,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.red.shade600, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade600, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            hintStyle: TextStyle(color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    IconData icon,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.red.shade600, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade600, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          items: items.map((e) => DropdownMenuItem(
            value: e,
            child: Row(
              children: [
                _getStatusIcon(e, label),
                const SizedBox(width: 8),
                Text(
                  e.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )).toList(),
          onChanged: onChanged,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _getStatusIcon(String value, String type) {
    if (type.contains("Severity")) {
      switch (value) {
        case "low":
          return Icon(Icons.circle, color: Colors.green.shade600, size: 12);
        case "medium":
          return Icon(Icons.circle, color: Colors.orange.shade600, size: 12);
        case "high":
          return Icon(Icons.circle, color: Colors.red.shade600, size: 12);
      }
    } else if (type.contains("Crowd")) {
      switch (value) {
        case "low":
          return Icon(Icons.circle, color: Colors.blue.shade400, size: 12);
        case "medium":
          return Icon(Icons.circle, color: Colors.orange.shade400, size: 12);
        case "high":
          return Icon(Icons.circle, color: Colors.red.shade400, size: 12);
        case "very_high":
          return Icon(Icons.circle, color: Colors.purple.shade600, size: 12);
      }
    } else {
      switch (value) {
        case "fire":
          return Icon(Icons.local_fire_department, color: Colors.red.shade600, size: 16);
        case "flood":
          return Icon(Icons.water, color: Colors.blue.shade600, size: 16);
        case "stampede":
          return Icon(Icons.groups, color: Colors.orange.shade600, size: 16);
        case "sos":
          return Icon(Icons.sos, color: Colors.purple.shade600, size: 16);
      }
    }
    return Icon(Icons.circle, color: Colors.grey.shade600, size: 12);
  }
}
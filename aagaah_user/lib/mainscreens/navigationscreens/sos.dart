import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final storage = const FlutterSecureStorage();
  final TextEditingController incidentController = TextEditingController();
  final ImagePicker picker = ImagePicker();
  File? selectedImage;
  bool sendingSos = false;
  bool submittingIncident = false;

  Future<void> sendSosAlert() async {
    setState(() => sendingSos = true);
    await _sendAlert(
      alertType: "sos",
      description: "User triggered SOS",
      severity: "high",
    );
    setState(() => sendingSos = false);
  }

  Future<void> submitIncidentReport() async {
    final description = incidentController.text.trim();
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter incident details"), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => submittingIncident = true);
    await _sendAlert(
      alertType: "incident",
      description: description,
      severity: "medium",
      imageFile: selectedImage,
    );
    setState(() {
      submittingIncident = false;
      incidentController.clear();
      selectedImage = null;
    });
  }

  Future<void> _sendAlert({
    required String alertType,
    required String description,
    required String severity,
    File? imageFile,
  }) async {
    try {
      final token = await storage.read(key: 'userToken');
      if (token == null || token.isEmpty) return;

      Location location = Location();
      LocationData locData = await location.getLocation();
      if (locData.latitude == null || locData.longitude == null) return;

      final uri = Uri.parse("https://aagah-zh1e.onrender.com/api/user/sos");
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['alertType'] = alertType
        ..fields['description'] = description
        ..fields['severity'] = severity
        ..fields['location'] = jsonEncode({
          "type": "Point",
          "coordinates": [locData.longitude, locData.latitude]
        });

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('photo', imageFile.path));
      }

      final response = await request.send();

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ $alertType sent successfully"), backgroundColor: Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Failed to send $alertType"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print("Error sending $alertType: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error sending $alertType"), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() => selectedImage = File(pickedFile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Emergency SOS"),
        backgroundColor: Colors.red.shade400,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: GestureDetector(
                onTap: sendingSos ? null : sendSosAlert,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: sendingSos ? Colors.grey : Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: sendingSos
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "SOS",
                            style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text("Report an Incident", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: incidentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Describe the incident...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            selectedImage != null
                ? Image.file(selectedImage!, height: 150)
                : const Text("No image selected"),
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Take Photo"),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: submittingIncident ? null : submitIncidentReport,
                  icon: const Icon(Icons.send),
                  label: submittingIncident ? const Text("Submitting...") : const Text("Submit Report"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
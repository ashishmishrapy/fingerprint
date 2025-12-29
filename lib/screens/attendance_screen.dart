import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _trainController = TextEditingController();
  final _dateController = TextEditingController();

  File? fingerprintFile;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> pickFingerprintFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['hex', 'txt'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        fingerprintFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> submitAttendance() async {
    if (_trainController.text.isEmpty || fingerprintFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all details")),
      );
      return;
    }

    setState(() => isSubmitting = true);

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://your-backend-api/attendance'),
    );

    request.fields['trainNumber'] = _trainController.text;
    request.fields['date'] = _dateController.text;

    request.files.add(
      await http.MultipartFile.fromPath(
        'fingerprint',
        fingerprintFile!.path,
      ),
    );

    final response = await request.send();

    setState(() => isSubmitting = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Attendance marked successfully")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to submit attendance")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text("Mark Attendance"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTextField(
              controller: _trainController,
              label: "Train Number",
              icon: Icons.train,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _dateController,
              label: "Date",
              icon: Icons.calendar_today,
              readOnly: true,
            ),
            const SizedBox(height: 24),

            /// Scan Fingerprint
            InkWell(
              onTap: pickFingerprintFile,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.indigo),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.fingerprint, size: 40, color: Colors.indigo),
                    const SizedBox(height: 8),
                    Text(
                      fingerprintFile == null
                          ? "Scan Fingerprint"
                          : "Fingerprint Selected",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitAttendance,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Mark Attendance",
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),

            const Spacer(),

            /// Register Link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("New staff? "),
                GestureDetector(
                  onTap: () {
                    // Navigate to registration screen
                  },
                  child: const Text(
                    "Register here",
                    style: TextStyle(
                      color: Colors.indigo,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

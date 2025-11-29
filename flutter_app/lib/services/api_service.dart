import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Use localhost for Web, 10.0.2.2 for Android Emulator
  // For real device, use your PC's IP address e.g. http://192.168.1.x:8000
  static const String baseUrl = 'http://localhost:8000'; 

  static Future<String?> login(String username, String password) async {
    try {
      final resp = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        body: {'username': username, 'password': password}, // OAuth2 form data
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final token = data['access_token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        return null; // Success
      } else {
        return 'Login failed: ${resp.body}';
      }
    } catch (e) {
      return 'Network error: $e';
    }
  }

  static Future<Map<String, dynamic>> aiScreen(String text) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/ai/screen?message=$text'),
      headers: {'Content-Type': 'application/json'},
    );
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  static Future<bool> createAppointment(String name, String nik, String complaint) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/appointments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'patient_name': name,
        'nik': nik,
        'complaint': complaint,
      }),
    );
    return resp.statusCode == 200;
  }

  static Future<List<dynamic>> getQueue() async {
    final resp = await http.get(Uri.parse('$baseUrl/appointments'));
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as List<dynamic>;
    }
    return [];
  }

  static Future<bool> updateStatus(int id, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    final resp = await http.put(
      Uri.parse('$baseUrl/appointments/$id/status?status=$status'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    return resp.statusCode == 200;
  }
}

import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  // Use 10.0.2.2 if using Android Emulator, or your IP if using a real phone
  final String baseUrl = "https://zuvy-backend-production.up.railway.app/api/master";

  Future<Map<String, dynamic>> loginMaster(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    return jsonDecode(response.body);
  }
}
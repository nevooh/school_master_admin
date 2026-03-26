import 'package:http/http.dart' as http;
import 'dart:convert';

class SchoolService {
  // Use localhost since you are running the PC app and Node.js on the same machine
  final String baseUrl = "https://zuvy-backend-production.up.railway.app/api/master";


  // 2️⃣ CREATE A SCHOOL
  Future<Map<String, dynamic>> addSchool(String token, Map schoolData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/schools'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
      body: jsonEncode(schoolData),
    );
    return jsonDecode(response.body);
  }
 Future<List<dynamic>> getSchools(String token) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/schools'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
    );

    print("Status Code: ${response.statusCode}"); // Add this
    print("Response Body: ${response.body}");     // Add this

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
  } catch (e) {
    print("Caught Error: $e"); // This will tell you if it's a Timeout or Refused
    throw Exception('Failed to load schools: $e');
  }
}
// Change int to dynamic to handle the UUID strings from your Postgres
Future<bool> toggleSchoolStatus(String token, dynamic schoolId) async {
  try {
    final response = await http.patch(
      Uri.parse('$baseUrl/schools/$schoolId/toggle'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      },
    );

    // It's helpful to see what happened if it fails
    if (response.statusCode != 200) {
      print("Toggle Failed: ${response.body}");
    }

    return response.statusCode == 200;
  } catch (e) {
    print("Service Error: $e");
    return false;
  }
}
}
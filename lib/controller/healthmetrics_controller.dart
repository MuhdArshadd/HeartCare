import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heartcare/utils/api_constants.dart';

class HealthMetricsController {
  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // --- Update Health Reading ---
  Future<Map<String, dynamic>> updateHealthReading(int riskId, double value1, double value2) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.updateHealthMetrics),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'riskId': riskId,
          'value1': value1,
          'value2': value2,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data['message'] ?? "Update successful",
          "category": data['category'] // e.g., "Stage 1 Hypertension"
        };
      }
      return {"success": false, "message": data['error'] ?? "Failed to update"};
    } catch (e) {
      return {"success": false, "message": "Connection Error: $e"};
    }
  }

  // --- Fetch Latest Reading for a specific type ---
  Future<String> getLatestReading(String readingType) async {
    try {
      final token = await _getToken();
      // We reuse the health readings endpoint we talked about earlier
      final response = await http.get(
        Uri.parse(ApiConstants.healthReadings),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> readings = data['data'];
        
        // Find the specific reading type (e.g., "Blood Pressure")
        final match = readings.firstWhere(
          (r) => r['readingType'] == readingType,
          orElse: () => null
        );

        return match != null ? match['category'] : "No data";
      }
      return "N/A";
    } catch (e) {
      return "Error";
    }
  }
}
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heartcare/model/treatment_model.dart';
import 'package:heartcare/utils/api_constants.dart';

class TreatmentController {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // --- Homepage & Treatment Screen: Fetch Treatments ---
  Future<List<TreatmentTimeline>> getTreatment(
      String page, int userId, DateTime treatmentDate) async {
    try {
      final token = await _getToken();

      String url =
          '${ApiConstants.getTreatments}?page=$page&date=${DateFormat('yyyy-MM-dd').format(treatmentDate)}';

      if (page == "Homepage") {
        int timelineId = getTimelineIdFromHour(treatmentDate.hour);
        url += '&timelineId=$timelineId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> rawTreatments = data['data'];

        Map<int, TreatmentTimeline> timelineMap = {};

        for (var row in rawTreatments) {
          int timelineId = row['treatmentTimesId'];

          TreatmentTask task = TreatmentTask(
            id: row['id'],
            treatmentCategory: row['category'],
            icon: getCategoryIcon(row['category']),
            name: row['name'],
            treatmentTimesId: timelineId,
            dosage: (row['dosage'] as num?)?.toDouble(),
            unit: row['unit'],
            sessionCount: row['sessionCount'],
            medicationType: row['medicationType'],
            notes: row['notes'],
            isCompleted: row['status'] == 'Completed',
            isSkipped: row['status'] == 'Skipped',
            lastActionTime: DateTime.now(),
          );

          if (!timelineMap.containsKey(timelineId)) {
            timelineMap[timelineId] = TreatmentTimeline(
              id: timelineId,
              name: getTimelineName(timelineId),
              timeRange: getTimeRange(timelineId),
              icon: getTimelineIcon(timelineId),
              treatments: [],
            );
          }
          timelineMap[timelineId]?.treatments.add(task);
        }
        return timelineMap.values.toList();
      }
      return [];
    } catch (e) {
      print('Error fetching treatments: $e');
      return [];
    }
  }

  // --- Treatment Screen: Log a Treatment (Checkmark/Skip) ---
  Future<bool> logTreatment(
      int userId, int treatmentId, DateTime date, String status) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.logTreatment),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'treatmentId': treatmentId,
          'date': DateFormat('yyyy-MM-dd').format(date),
          'status': status
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error logging treatment: $e');
      return false;
    }
  }

  // --- Add Treatment Screen: Save New Treatment ---
  Future<bool> addTreatment(
      int userId, Map<String, dynamic> treatmentData) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.addTreatment),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode(treatmentData),
      );

      return response.statusCode == 201;
    } catch (e) {
      print("Error adding treatment: $e");
      return false;
    }
  }

  // --- Treatment Screen: Get Active Timelines for Local Notifications ---
  Future<List<int>> getTreatmentTimelineID(int userID) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.activeTimelines),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<int>.from(data['data']);
      }
      return [];
    } catch (error) {
      print("Error fetching active timelines: $error");
      return [];
    }
  }

  // --- Treatment Screen: Stop/Archive a Treatment ---
  Future<bool> updateStatusTreatment(int treatmentId) async {
    try {
      final token = await _getToken();
      final response = await http.put(
        Uri.parse(ApiConstants.stopTreatment),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'treatmentId': treatmentId}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Error stopping treatment: $e");
      return false;
    }
  }

  // ===========================================================================
  // UI HELPER METHODS (Stays in Flutter)
  // ===========================================================================

  String getTimelineName(int treatmentTimesId) {
    switch (treatmentTimesId) {
      case 1:
        return 'Morning';
      case 2:
        return 'Afternoon';
      case 3:
        return 'Evening';
      case 4:
        return 'Night';
      default:
        return 'Unknown';
    }
  }

  String getTimeRange(int treatmentTimesId) {
    switch (treatmentTimesId) {
      case 1:
        return '6:00 AM – 11:59 AM';
      case 2:
        return '12:00 PM – 5:59 PM';
      case 3:
        return '6:00 PM – 8:59 PM';
      case 4:
        return '9:00 PM – 5:59 AM';
      default:
        return 'Unknown';
    }
  }

  int getTimelineIdFromHour(int hour) {
    if (hour >= 6 && hour < 12) return 1;
    if (hour >= 12 && hour < 18) return 2;
    if (hour >= 18 && hour < 21) return 3;
    return 4;
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Medication':
        return Icons.medication;
      case 'Supplement':
        return Icons.local_pharmacy;
      case 'Diet':
        return Icons.restaurant;
      case 'Physical Activity':
        return Icons.directions_run;
      default:
        return Icons.help_outline;
    }
  }

  IconData getTimelineIcon(int treatmentTimesId) {
    switch (treatmentTimesId) {
      case 1:
        return Icons.wb_sunny;
      case 2:
        return Icons.light_mode;
      case 3:
        return Icons.nights_stay;
      case 4:
        return Icons.bedtime;
      default:
        return Icons.help_outline;
    }
  }
}

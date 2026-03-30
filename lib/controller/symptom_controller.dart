import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heartcare/utils/api_constants.dart';

class SymptomController {
  
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // --- Add Symptom ---
  Future<bool> addSymptom(int userId, List<int> selectedIds, bool symptomActive) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.addSymptom),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'selectedIds': selectedIds,
          'symptomActive': symptomActive,
        }),
      );
      
      return response.statusCode == 201;
    } catch (e) {
      print("Error adding symptom: $e");
      return false;
    }
  }

  // --- Get Active Symptom IDs ---
  Future<List<int>> getSymptomsActiveID(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.userSymptoms), 
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Map<String, dynamic> rawSymptoms = data['data'];
        
        List<int> activeIds = [];
        rawSymptoms.forEach((key, value) {
          if (value['isActive'] == true) {
            activeIds.add(value['symptomId']);
          }
        });
        return activeIds;
      }
      return [];
    } catch (e) {
      print("Error fetching active symptom IDs: $e");
      return [];
    }
  }

  // --- Get All User Symptoms ---
  Future<Map<String, Map<String, dynamic>>> getUserSymptoms(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.userSymptoms),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Map<String, Map<String, dynamic>> symptoms = {};
        Map<String, dynamic> rawSymptoms = data['data'];
        
        rawSymptoms.forEach((key, value) {
          final date = DateTime.parse(value['lastUpdate']);
          symptoms[key] = {
            'isActive': value['isActive'],
            'lastUpdate': '${date.day}/${date.month}/${date.year}',
            'userSymptomId': value['userSymptomId'],
            'symptomId': value['symptomId']
          };
        });
        return symptoms;
      }
      return {};
    } catch (e) {
      print("Error fetching user symptoms: $e");
      return {};
    }
  }

  // --- Fetch Symptom Logs ---
  Future<List<Map<String, dynamic>>> fetchSymptomLogs(int userSymptomId, DateTime symptomDate) async {
    try {
      final token = await _getToken();
      final dateStr = DateFormat('yyyy-MM-dd').format(symptomDate);
      
      final response = await http.get(
        Uri.parse('${ApiConstants.symptomLogs}?userSymptomId=$userSymptomId&date=$dateStr'), // Using Constant
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> logs = data['data'];
        
        return logs.map((row) {
          final DateTime recordDate = DateTime.parse(row['recorded_at_date']);
          final TimeOfDay recordTime = _parseTimeFromString(row['recorded_time'] ?? row['time']);
          final int severityInt = row['severity'] is int ? row['severity'] : int.parse(row['severity'].toString());
          
          return {
            'date': '${recordDate.day}/${recordDate.month}/${recordDate.year}',
            'time': _formatTo12Hour(recordTime),
            'severity': _severityLevelText(severityInt),
            'notes': row['notes'] ?? '',
          };
        }).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching symptom logs: $e");
      return [];
    }
  }

  // --- Update Symptom Status ---
  Future<bool> updateSymptomStatus(int userLogId, int symptomId, bool activeStatus) async {
    try {
      final token = await _getToken();
      final response = await http.put(
        Uri.parse(ApiConstants.updateSymptomStatus),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'userSymptomId': userLogId,
          'symptomId': symptomId,
          'activeStatus': activeStatus
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print("Error updating symptom active status: $e");
      return false;
    }
  }

  // --- Add Symptom Log ---
  Future<bool> addSymptomLog(int userSymptomLogId, DateTime logDate, TimeOfDay logTime, String logSeverity, String logNotes) async {
    try {
      final token = await _getToken();
      int severityLevelIndex = _severityLevel(logSeverity);

      final response = await http.post(
        Uri.parse(ApiConstants.addSymptomLog),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'user_symptom_id': userSymptomLogId,
          'date': DateFormat('yyyy-MM-dd').format(logDate),
          'time': "${logTime.hour.toString().padLeft(2, '0')}:${logTime.minute.toString().padLeft(2, '0')}:00",
          'severity': severityLevelIndex,
          'notes': logNotes,
        }),
      );
      
      return response.statusCode == 201;
    } catch (e) {
      print("Error adding symptom log: $e");
      return false;
    }
  }

  // --- Get Weekly Severity Averages ---
  Future<Map<String, double>> getWeeklySeverityAverages(int userSymptomId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.weeklySymptomAverages}/$userSymptomId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      final Map<String, double> dailyAverages = {
        'Mon': 0.0, 'Tue': 0.0, 'Wed': 0.0, 'Thu': 0.0, 
        'Fri': 0.0, 'Sat': 0.0, 'Sun': 0.0
      };

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> weeklyData = data['data'];
        
        for (var row in weeklyData) {
          dailyAverages[row['day_label']] = (row['average_severity'] as num).toDouble();
        }
      }
      return dailyAverages;
    } catch (e) {
      print("Error retrieving weekly severity averages: $e");
      return {
        'Mon': 0.0, 'Tue': 0.0, 'Wed': 0.0, 'Thu': 0.0, 
        'Fri': 0.0, 'Sat': 0.0, 'Sun': 0.0
      };
    }
  }

  // ===========================================================================
  // UI HELPER METHODS (Stays in Flutter)
  // ===========================================================================

  String _severityLevelText (int severity) {
    if (severity == 1) return "Low";
    if (severity == 2) return "Medium";
    if (severity == 3) return "High";
    return "N/A";
  }

  int _severityLevel (String severity) {
    if (severity == "Low") return 1;
    if (severity == "Medium") return 2;
    if (severity == "High") return 3;
    return 0;
  }

  String _formatTo12Hour(TimeOfDay time) {
    final hour = time.hour;
    final minute = time.minute;
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $suffix';
  }

  TimeOfDay _parseTimeFromString(String timeString) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }
}
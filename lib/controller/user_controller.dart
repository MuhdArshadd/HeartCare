import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:heartcare/model/user_model.dart';
import 'package:http/http.dart' as http;
import 'package:heartcare/utils/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserController {

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // --- Auth: Login ---
  Future<UserModel?> userLogin(String username, String password, String? fcmToken) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'fcm_token': fcmToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', data['token']);
        return UserModel.fromMap(data['user']);
      } else {
        print("Login failed: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error communicating with backend: $e");
      return null;
    }
  }

  // --- Auth: Registration ---
  Future<bool> userSignUp(UserModel user) async {
    try {
      String? base64Image;
      if (user.profileImage != null && user.profileImage!.isNotEmpty) {
        base64Image = base64Encode(user.profileImage!);
      }

      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': user.username,
          'fullname': user.fullname,
          'email_address': user.emailAddress,
          'password': user.password,
          'profile_image': base64Image,
        }),
      );

      return response.statusCode == 201; 
    } catch (e) {
      print("Error signing up: $e");
      return false;
    }
  }

  // --- Profile Setup: Complete Demographics ---
  Future<String> userCompleteProfile(UserModel user) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.profileComplete),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'age': user.age,
          'sex': user.sex,
          'body_weight': user.bodyWeight,
          'height': user.height,
          'family_history_cvd': user.familyHistoryCvd,
          'ethnicity_group': user.ethnicityGroup,
          'marital_status': user.maritalStatus,
          'employment_status': user.employmentStatus,
          'education_level': user.educationLevel,
        }),
      );

      if (response.statusCode == 200) {
        return "User profile saved successfully.";
      } else {
        return "Failed to save profile: ${response.body}";
      }
    } catch (e) {
      print("Error completing profile: $e");
      return "Error: $e";
    }
  }

  // --- Profile Setup: Update Risk Factors ---
  Future<void> insertUserRiskFactors(int userId, Map<String, bool> riskPresenceMap) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.updateRiskFactors),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'risks': riskPresenceMap}),
      );

      if (response.statusCode != 200) {
        print("Warning: Backend failed to update risk factors.");
      }
    } catch (e) {
      print("Error inserting risk factors: $e");
    }
  }

  // --- Auth: Request Reset Code ---
  Future<String?> sendPasswordResetCode(String email) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.forgotPassword),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email_address': email}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['code'];
      } else {
        return null;
      }
    } catch (e) {
      print("Error sending reset code: $e");
      return null;
    }
  }

  // --- Auth: Update Password ---
  Future<bool> updatePassword(String email, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.resetPassword),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email_address': email, 'new_password': newPassword}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Error updating password: $e");
      return false;
    }
  }

  // --- Diagnose Screen: Save Local CVD Prediction to Database ---
  Future<bool> saveDiagnosisResult(String riskLevel) async {
    try {
      final token = await _getToken();
      
      final response = await http.post(
        Uri.parse(ApiConstants.predictCVD), 
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({
          'riskLevel': riskLevel,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true; 
      }
      return false;
    } catch (e) {
      print("Save Prediction API Error: $e");
      return false;
    }
  }

  // --- Diagnose Screen: Generate AI Treatment ---
  Future<String?> generateAITreatment() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.aiGenerateTreatment),
        headers: {'Authorization': 'Bearer $token'}
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return jsonEncode(data['data']); 
      }
      return null;
    } catch (e) {
      print("AI Treatment API Error: $e");
      return null;
    }
  }

  // --- Homepage: Get Dashboard Stats ---
  Future<Map<String, String>> fetchRiskLevelAndLastDiagnose(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.dashboardStats),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "riskLevel": data['riskLevelFull'] ?? "Unidentified",
          "lastDiagnose": data['lastDiagnose'] != null 
              ? DateFormat('dd/MM/yyyy').format(DateTime.parse(data['lastDiagnose'])) 
              : "None",
        };
      }
      return {"riskLevel": "Unidentified", "lastDiagnose": "None"};
    } catch (e) {
      print('Error fetching dashboard stats: $e');
      return {"riskLevel": "Unidentified", "lastDiagnose": "None"};
    }
  }

  // --- Homepage: Get Health Readings Grid ---
  Future<List<Map<String, dynamic>>> fetchHealthReadings(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.healthReadings),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> readings = data['data'];
        
        return readings.map((r) => {
          'readingType': r['readingType'],
          'category': r['category'],
          'lastUpdate': r['lastUpdate'] != 'Unknown' 
              ? DateFormat('dd/MM/yyyy').format(DateTime.parse(r['lastUpdate']))
              : 'Unknown',
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching health readings: $e');
      return [];
    }
  }

  // --- Profile Screen: Get Health Status (Dashboard Stats) ---
  Future<Map<String, String>> getHeartHealthStatusAndSmoking(int userID) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.dashboardStats),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        String formattedDate = 'Never';
        if (data['lastDiagnose'] != null) {
          formattedDate = DateFormat('dd MMM yyyy').format(DateTime.parse(data['lastDiagnose']));
        }

        return {
          'heartHealthStatus': data['heartHealthStatus'] ?? 'Not Available',
          'lastCheckup': formattedDate,
          'smokingStatus': data['smokingStatus'] ?? 'No',
        };
      }
    } catch (e) {
      print("Error fetching Heart Health Status: $e");
    }
    
    return {
      'heartHealthStatus': 'Not Available',
      'lastCheckup': 'Never',
      'smokingStatus': 'No'
    };
  }

  // --- Diagnose Screen: Get CVD Checklist ---
  Future<Map<String, Map<String, String>>> getCVDpresence(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.cvdChecklist),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Map<String, dynamic> rawRisks = data['data'];
        
        // The JS returns a Map where keys are the risk names
        return rawRisks.map((name, details) => MapEntry(name, {
          'description': details['description'].toString(),
          'status': details['status'].toString(),
          'date': details['date'] != null 
              ? DateFormat('dd/MM/yyyy').format(DateTime.parse(details['date'])) 
              : 'N/A'
        }));
      }
    } catch (e) {
      print("Error fetching CVD presence: $e");
    }
    return {};
  }

  // --- Diagnose Screen: Get Active Symptoms ---
  Future<Map<String, String>> getUserActiveSymptoms(int userId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/health/active-symptoms'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Map<String, dynamic> rawSymptoms = data['data'];
        
        // JS returns: { "Symptom Name": "Timestamp" }
        return rawSymptoms.map((name, timestamp) => MapEntry(
          name, 
          DateFormat('dd/MM/yyyy').format(DateTime.parse(timestamp))
        ));
      }
    } catch (e) {
      print("Error fetching active symptoms: $e");
    }
    return {};
  }

  // --- Diagnose Screen: Save Final Result ---
  Future<void> updateCVDResult(int userId, bool isHighRisk) async {
    try {
      final token = await _getToken();
      await http.post(
        Uri.parse(ApiConstants.updateCvdResult),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        // JS expects 'bool_result'
        body: jsonEncode({'bool_result': isHighRisk}),
      );
    } catch (e) {
      print("Error updating CVD result: $e");
    }
  }

  // --- Profile Screen: Save Edits ---
  Future<bool> updateUserInfo(UserModel user, bool isSmoking) async {
    try {
      final token = await _getToken();
      
      String? base64Image;
      if (user.profileImage != null && user.profileImage!.isNotEmpty) {
        base64Image = base64Encode(user.profileImage!);
      }

      final response = await http.put(
        Uri.parse(ApiConstants.profileUpdate),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'fullname': user.fullname,
          'email_address': user.emailAddress,
          'age': user.age,
          'sex': user.sex,
          'family_history_cvd': user.familyHistoryCvd,
          'marital_status': user.maritalStatus,
          'employment_status': user.employmentStatus,
          'education_level': user.educationLevel,
          'profile_image': base64Image,
          'is_smoking': isSmoking 
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // --- Family Mode: Get Members ---
  Future<List<Map<String, dynamic>>> getFamilyMemberList(int currentUserId) async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse(ApiConstants.getFamily),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        List<dynamic> rawMembers = data['family']; 
        
        return rawMembers.map((m) => {
          "userId": m['user_id'], 
          "name": m['fullname'],  
          "lat": m['temp_latitude'] != null ? double.tryParse(m['temp_latitude'].toString()) : 0.0,
          "lng": m['temp_longitude'] != null ? double.tryParse(m['temp_longitude'].toString()) : 0.0,
          "status": m['bool_result'] == true ? "High Risk" : (m['bool_result'] == false ? "Low Risk" : "Unidentified"),
          "isMe": m['is_me'],
          "fcm_token": m['fcm_token']
        }).toList();
      }
      return [];
    } catch (e) {
      print("Error fetching family members: $e");
      return [];
    }
  }

  // --- Family Mode: Add or Remove Member ---
  Future<bool> addOrRemoveFamilyMember(bool isRemove, int userFamilyID, int requesterId, int removeId) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.manageFamily),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'action': isRemove ? 'remove' : 'add',
          'targetId': isRemove ? removeId : userFamilyID 
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print("Error managing family list: $e");
      return false;
    }
  }

  // --- Family Mode: Send Poke Notification ---
  Future<bool> sendFamilyPoke(int targetUserId) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.sendPoke),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'targetUserId': targetUserId}),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print("Error sending poke: $e");
      return false;
    }
  }

  // --- Background: Update Location ---
  Future<bool> updateLocation(int userID, double latitude, double longitude) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.updateLocation),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'latitude': latitude, 'longitude': longitude}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- Background: Update FCM Token ---
  Future<void> saveUserToken(int userId, String fcmToken) async {
    try {
      final token = await _getToken();
      await http.post(
        Uri.parse(ApiConstants.updateFcmToken),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'fcm_token': fcmToken}),
      );
    } catch (e) {
      print("Error saving FCM token: $e");
    }
  }

  // --- Chatbot Screen: Send Message to AI ---
  Future<String> runConversation(String message) async {
    try {
      final token = await _getToken();
      final response = await http.post(
        Uri.parse(ApiConstants.aiChat),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({'message': message}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'] ?? "I couldn't understand that.";
      } else {
        return "Error connecting to the AI server.";
      }
    } catch (e) {
      print("Chatbot Error: $e");
      return "An unexpected network error occurred.";
    }
  }

  bool hasMissingUserData(UserModel user) {
    final fieldsToCheck = [
      user.username,
      user.fullname,
      user.emailAddress,
      user.password,
      user.age,
      user.sex,
      user.bodyWeight,
      user.height,
      user.familyHistoryCvd,
      user.ethnicityGroup,
      user.maritalStatus,
      user.employmentStatus,
      user.educationLevel,
    ];

    for (final field in fieldsToCheck) {
      if (field == null || field.toString().trim().toUpperCase() == "N/A") {
        return true;
      }
    }
    return false;
  }
}
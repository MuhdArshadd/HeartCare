import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  // 1. The Base URL (Dynamically pulled from .env)
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:3000/api';

  // --- Auth Section ---
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get forgotPassword => '$baseUrl/auth/forgot-password';
  static String get resetPassword => '$baseUrl/auth/reset-password';

  // --- Profile Section ---
  static String get profileComplete => '$baseUrl/profile/complete';
  static String get profileUpdate => '$baseUrl/profile/update';
  static String get updateLocation => '$baseUrl/profile/location';
  static String get updateFcmToken => '$baseUrl/profile/update-token';

// --- Health & Stats Section ---
  static String get dashboardStats => '$baseUrl/health/dashboard-stats';
  static String get healthReadings => '$baseUrl/health/readings';
  static String get updateHealthMetrics => '$baseUrl/health-metrics/update';
  static String get updateRiskFactors => '$baseUrl/health/risk-factors';
  static String get cvdChecklist => '$baseUrl/health/risks';
  static String get updateCvdResult => '$baseUrl/health/cvd-result';

  // --- Treatment Section ---
  static String get getTreatments => '$baseUrl/treatment';
  static String get logTreatment => '$baseUrl/treatment/log';
  static String get addTreatment => '$baseUrl/treatment/add';
  static String get activeTimelines => '$baseUrl/treatment/active-timelines';
  static String get stopTreatment => '$baseUrl/treatment/stop';

  // --- Symptom Section ---
  static String get addSymptom => '$baseUrl/symptom/add';
  static String get userSymptoms => '$baseUrl/symptom/user';
  static String get symptomLogs => '$baseUrl/symptom/logs';
  static String get updateSymptomStatus => '$baseUrl/symptom/status';
  static String get addSymptomLog => '$baseUrl/symptom/log';
  static String get weeklySymptomAverages => '$baseUrl/symptom/weekly-averages'; // Usage: '$weeklySymptomAverages/$id'

  // --- Family Section ---
  static String get getFamily => '$baseUrl/family';
  static String get manageFamily => '$baseUrl/family/manage';

  // --- AI & ML Section ---
  static String get predictCVD => '$baseUrl/prediction/analyze';
  static String get aiChat => '$baseUrl/ai/chat';
  static String get aiGenerateTreatment => '$baseUrl/ai/generate-treatment';

  // --- Notifications Section ---
  static String get sendPoke => '$baseUrl/notifications/poke';
}
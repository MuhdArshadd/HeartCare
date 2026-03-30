import 'dart:convert'; 
import 'dart:typed_data';


class UserModel {
  final int userID; //Not Null but for register je will ignore
  final String username; //Not Null
  final String fullname; //Not Null
  final String emailAddress; //Not Null
  final String password; //Not Null
  final int? age; //Nullable
  final String? sex; //Nullable
  final double? bodyWeight; //Nullable
  final double? height; //Nullable
  final bool? familyHistoryCvd; //Nullable
  final String? ethnicityGroup; //Nullable
  final String? maritalStatus; //Nullable
  final String? employmentStatus; //Nullable
  final String? educationLevel; //Nullable
  final Uint8List? profileImage; //Nullable
  final int? generatedID; //Not Null but for register je will ignore

  // Constructor to initialize the attributes
  UserModel({
    required this.userID,
    required this.username,
    required this.fullname,
    required this.emailAddress,
    required this.password,
    this.age,
    this.sex,
    this.bodyWeight,
    this.height,
    this.familyHistoryCvd,
    this.ethnicityGroup,
    this.maritalStatus,
    this.employmentStatus,
    this.educationLevel,
    this.profileImage,
    this.generatedID,
  });

  // Convert the UserModel to a Map for database insertion
  Map<String, dynamic> toMap() {
    return {
      'user_id': userID,
      'username': username,
      'fullname': fullname,
      'email_address': emailAddress,
      'password': password,
      'age': age,
      'sex': sex,
      'body_weight': bodyWeight,
      'height': height,
      'family_history_cvd': familyHistoryCvd,
      'ethnicity_group': ethnicityGroup,
      'marital_status': maritalStatus,
      'employment_status': employmentStatus,
      'education_level': educationLevel,
      'profile_image': profileImage,
      'generated_id': generatedID
    };
  }

  // Convert a Map to a UserModel object
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userID: map['user_id'],
      username: map['username'] ?? '',
      fullname: map['fullname'] ?? '',
      emailAddress: map['email_address'] ?? '',
      password: map['password'] ?? '',
      age: map['age'],
      sex: map['sex'],
      
      bodyWeight: _parseDouble(map['body_weight']),
      height: _parseDouble(map['height']),
      
      familyHistoryCvd: map['family_history_cvd'] is int 
          ? map['family_history_cvd'] == 1 
          : map['family_history_cvd'],
          
      ethnicityGroup: map['ethnicity_group'],
      maritalStatus: map['marital_status'],
      employmentStatus: map['employment_status'],
      educationLevel: map['education_level'],
      profileImage: _parseImage(map['profile_image']),
      generatedID: map['generated_id'],
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static Uint8List? _parseImage(dynamic imgData) {
    if (imgData == null) return null;

    try {
      List<int> codes;

      // 1. Extract the list of numbers from the Node.js Buffer object
      if (imgData is Map && imgData.containsKey('data')) {
        codes = List<int>.from(imgData['data']);
      } else if (imgData is List) {
        codes = List<int>.from(imgData);
      } else {
        return null;
      }

      // 2. Convert those ASCII codes back into a Base64 String
      // [47, 57, 106] becomes "/9j"
      String base64String = String.fromCharCodes(codes);

      // 3. Finally, decode the Base64 string into real image bytes
      return base64Decode(base64String);
    } catch (e) {
      print("Error decoding profile image: $e");
      return null;
    }
  }

  UserModel copyWith({
    String? fullname,
    String? emailAddress,
    int? age,
    String? sex,
    bool? familyHistoryCvd,
    String? maritalStatus,
    String? employmentStatus,
    String? educationLevel,
    Uint8List? profileImage,
  }) {
    return UserModel(
      userID: this.userID, // Preserve existing ID
      username: this.username, // Preserve existing username
      fullname: fullname ?? this.fullname,
      emailAddress: emailAddress ?? this.emailAddress,
      password: this.password, // Preserve existing password
      age: age ?? this.age, // Preserve existing age
      sex: sex ?? this.sex, // Preserve existing sex
      bodyWeight: this.bodyWeight, // Preserve existing body weight
      height: this.height, // Preserve existing height
      familyHistoryCvd: familyHistoryCvd ?? this.familyHistoryCvd,
      ethnicityGroup: this.ethnicityGroup, // Preserve existing ethnicity group
      maritalStatus: maritalStatus ?? this.maritalStatus,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      educationLevel: educationLevel ?? this.educationLevel,
      profileImage: profileImage ?? this.profileImage,
      generatedID: this.generatedID, // Preserve existing generated ID
    );
  }

}

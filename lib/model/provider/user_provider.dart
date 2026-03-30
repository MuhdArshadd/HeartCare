import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heartcare/model/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  String? _token; 

  UserModel? get user => _user;
  String? get token => _token;
  
  bool get isLoggedIn => _user != null && _token != null;

  void setAuthData(UserModel newUser, String newToken) {
    _user = newUser;
    _token = newToken;
    _saveAuthToPrefs();
    notifyListeners();
  }

  void setUser(UserModel updatedUser) {
    _user = updatedUser;
    _saveAuthToPrefs();
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    _token = null;
    _removeAuthFromPrefs();
    notifyListeners();
  }

  Future<void> loadAuthFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    final storedToken = prefs.getString('jwt_token');

    if (userJson != null && storedToken != null) {
      _user = UserModel.fromMap(jsonDecode(userJson));
      _token = storedToken;
      notifyListeners();
    }
  }

  Future<void> _saveAuthToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_user != null) {
      prefs.setString('user', jsonEncode(_user!.toMap()));
    }
    if (_token != null) {
      prefs.setString('jwt_token', _token!);
    }
  }

  Future<void> _removeAuthFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('jwt_token');
  }
}
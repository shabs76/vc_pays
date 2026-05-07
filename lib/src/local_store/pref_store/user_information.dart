import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:walls_schedules_pay/src/models/user_data_modules.dart';

class UserInformationPrefStore {
  // Private constructor
  UserInformationPrefStore._();

  // Single instance
  static final UserInformationPrefStore _instance =
      UserInformationPrefStore._();

  // Public getter for the instance
  static UserInformationPrefStore get instance => _instance;

  SharedPreferences? _prefs;
  final String _userDataKey = "userDataKey";
  final String _userTokenKey = "userTokenKey";

  // Helper method to ensure SharedPreferences is initialized
  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> saveLoginInfo(LoginDataModel logInfo) async {
    final prefs = await _preferences;
    await prefs.setString(_userTokenKey, jsonEncode(logInfo.toJson()));
  }

  Future<LoginDataModel?> getLoginInfo() async {
    final prefs = await _preferences;
    String? data = prefs.getString(_userTokenKey);
    if (data == null) {
      return null;
    }
    return LoginDataModel.fromJson(jsonDecode(data));
  }

  Future<void> clearLoginInfo() async {
    final prefs = await _preferences;
    await prefs.remove(_userTokenKey);
  }

  Future<void> saveUserData(UserDataModel userData) async {
    final prefs = await _preferences;
    await prefs.setString(_userDataKey, jsonEncode(userData.toJson()));
  }

  Future<UserDataModel?> getUserData() async {
    final prefs = await _preferences;
    String? data = prefs.getString(_userDataKey);
    if (data == null) {
      return null;
    }
    return UserDataModel.fromJson(jsonDecode(data));
  }

  Future<void> clearUserData() async {
    final prefs = await _preferences;
    await prefs.remove(_userDataKey);
  }
}

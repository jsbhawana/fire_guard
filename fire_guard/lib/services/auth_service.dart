import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'fire_guard_users';

  // Load user map: email -> user_data_map
  static Future<Map<String, dynamic>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_usersKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      // Initialize with default admin user
      final defaultUsers = {
        'admin@fireguard.local': {
          'email': 'admin@fireguard.local',
          'password': 'password123',
          'biometricEnabled': false,
        }
      };
      await prefs.setString(_usersKey, json.encode(defaultUsers));
      return defaultUsers;
    }
    try {
      return Map<String, dynamic>.from(json.decode(jsonStr));
    } catch (_) {
      return {};
    }
  }

  static Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, json.encode(users));
  }

  // Register a new user
  static Future<bool> registerUser(String email, String password) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (users.containsKey(normalizedEmail)) {
      return false; // User already exists
    }
    users[normalizedEmail] = {
      'email': normalizedEmail,
      'password': password,
      'biometricEnabled': false,
    };
    await _saveUsers(users);
    return true;
  }

  // Authenticate user
  static Future<bool> authenticateUser(String email, String password) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (!users.containsKey(normalizedEmail)) {
      return false;
    }
    final userData = users[normalizedEmail];
    return userData['password'] == password;
  }

  // Check if biometric is enabled for a user
  static Future<bool> isBiometricEnabled(String email) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (!users.containsKey(normalizedEmail)) {
      return false;
    }
    return users[normalizedEmail]['biometricEnabled'] == true;
  }

  // Enable/disable biometric for a user
  static Future<void> setBiometricEnabled(String email, bool enabled) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (users.containsKey(normalizedEmail)) {
      users[normalizedEmail]['biometricEnabled'] = enabled;
      await _saveUsers(users);
    }
  }

  // Reset password
  static Future<bool> resetPassword(String email, String newPassword) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    if (!users.containsKey(normalizedEmail)) {
      return false;
    }
    users[normalizedEmail]['password'] = newPassword;
    await _saveUsers(users);
    return true;
  }

  // Check if email exists
  static Future<bool> userExists(String email) async {
    final users = await _loadUsers();
    final normalizedEmail = email.trim().toLowerCase();
    return users.containsKey(normalizedEmail);
  }
}

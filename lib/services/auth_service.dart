import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _usersKey = 'app_users';
  static const String _currentUserKey = 'current_user_email';

  // Get all users from "memory backend"
  Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersString = prefs.getString(_usersKey);
    if (usersString == null) return {};
    return jsonDecode(usersString) as Map<String, dynamic>;
  }

  // Save all users
  Future<void> _saveUsers(Map<String, dynamic> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  // Signup
  Future<String?> signUp(String name, String email, String password) async {
    final users = await _getUsers();
    if (users.containsKey(email)) {
      return 'Account with this email already exists.';
    }
    users[email] = {
      'name': name,
      'password': password, // In a real app, hash this!
    };
    await _saveUsers(users);
    
    // Automatically log in
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, email);
    return null; // Success
  }

  // Login
  Future<String?> logIn(String email, String password) async {
    final users = await _getUsers();
    if (!users.containsKey(email)) {
      return 'No account found for this email.';
    }
    if (users[email]['password'] != password) {
      return 'Incorrect password.';
    }
    
    // Set current user
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, email);
    return null; // Success
  }

  // Forgot Password
  Future<String?> resetPassword(String email, String newPassword) async {
    final users = await _getUsers();
    if (!users.containsKey(email)) {
      return 'No account found for this email.';
    }
    users[email]['password'] = newPassword;
    await _saveUsers(users);
    return null; // Success
  }

  // Get current logged in user name
  Future<String?> getCurrentUserName() async {
    final profile = await getUserProfile();
    return profile?['name'];
  }

  // Get current logged in user email
  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  // Get full user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    final email = await getCurrentUserEmail();
    if (email == null) return null;

    final users = await _getUsers();
    if (users.containsKey(email)) {
      return users[email];
    }
    return null;
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> newProfileData) async {
    final email = await getCurrentUserEmail();
    if (email == null) return;

    final users = await _getUsers();
    if (users.containsKey(email)) {
      // Merge new data with existing data
      users[email] = {
        ...users[email],
        ...newProfileData,
      };
      await _saveUsers(users);
    }
  }

  // Check if logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_currentUserKey);
  }

  // Logout
  Future<void> logOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}

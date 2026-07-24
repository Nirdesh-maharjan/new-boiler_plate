import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:newboiler_plate/utilities/api_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Model class to represent the user data structure
class UserProfile {
  final String id;
  final String fname;
  final String lname;
  final String email;
  final String platform;
  final String type;
  final String status;
  final bool isOnline;
  final List<dynamic> photos;
  final Map<String, dynamic> detail;
  final Map<String, dynamic> verification;
  final String? address;
  final List<dynamic> routes;
  final List<dynamic> engagedBy;
  final List<dynamic> match;
  final List<dynamic> matchBy;

  UserProfile({
    required this.id,
    required this.fname,
    required this.lname,
    required this.email,
    required this.platform,
    required this.type,
    required this.status,
    required this.isOnline,
    required this.photos,
    required this.detail,
    required this.verification,
    this.address,
    required this.routes,
    required this.engagedBy,
    required this.match,
    required this.matchBy,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      fname: json['fname'],
      lname: json['lname'],
      email: json['email'],
      platform: json['platform'],
      type: json['type'],
      status: json['status'],
      isOnline: json['isOnline'],
      photos: json['photos'],
      detail: json['detail'],
      verification: json['verification'],
      address: json['address'],
      routes: json['routes'],
      engagedBy: json['engagedBy'],
      match: json['match'],
      matchBy: json['matchBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fname': fname,
      'lname': lname,
      'email': email,
      'platform': platform,
      'type': type,
      'status': status,
      'isOnline': isOnline,
      'photos': photos,
      'detail': detail,
      'verification': verification,
      'address': address,
      'routes': routes,
      'engagedBy': engagedBy,
      'match': match,
      'matchBy': matchBy,
    };
  }

  // Helper method to get full name
  String get fullName => '$fname $lname';

  // Helper method to get profile photo URL
  String? get profilePhotoUrl {
    if (photos.isNotEmpty && photos[0]['photoUrl'] != null) {
      return photos[0]['photoUrl'];
    }
    return null;
  }
}
// Add specific error types
enum LoginError {
  none,
  unauthorized,
  forbidden,
  notFound,
  networkError,
  serverError,
}
class ProfileProvider extends ChangeNotifier {
  UserProfile? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  static const String _userStorageKey = '@user_profile';
  
  // (LoginError enum is declared at top-level)
  LoginError _loginErrorType = LoginError.none;
  
  UserProfile? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get errorMessage => _errorMessage;
  LoginError get loginErrorType => _loginErrorType;
  
  // Check if user is authorized (based on stored data)
  bool get isAuthorizedUser {
    // You can add additional checks here
    // For example, check user type, role, etc.
    return _currentUser != null && 
           _currentUser?.status == 'ACTIVE' &&
           _currentUser?.type == 'AUTHORIZED'; // Adjust based on your API
  }
  
  Future<bool> continueWithEmail(String email) async {
    _isLoading = true;
    _errorMessage = null;
    _loginErrorType = LoginError.none;
    notifyListeners();
    
    try {
      final requestData = {
        'email': email,
        'platform': 'MOBILE',
        'loginType': 'EMAIL',
      };
      
      print('📤 Attempting login for: $email');
      
      Response response = await allAPI(
        '/v1/api/continue_with',
        method: HttpMethod.post,
        data: requestData,
        saveToken: true,
      );
      
      print('✅ Status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Parse user data
        Map<String, dynamic> userData = response.data['data'] ?? response.data;
        
        // ✅ CRITICAL: Check if the user is authorized/selected
        if (_isUserAuthorized(userData)) {
          _currentUser = UserProfile.fromJson(userData);
          await _saveUserToStorage(_currentUser!);
          
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          // User exists but is not authorized
          _loginErrorType = LoginError.forbidden;
          _errorMessage = 'Access denied. You are not authorized to use this app.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
      
      _errorMessage = 'Login failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
      
    } on DioException catch (e) {
      // Handle specific HTTP error codes
      final statusCode = e.response?.statusCode;
      
      if (statusCode == 401) {
        _loginErrorType = LoginError.unauthorized;
        _errorMessage = 'Invalid email or credentials.';
      } else if (statusCode == 403) {
        _loginErrorType = LoginError.forbidden;
        _errorMessage = 'Access Denied! You are not an authorized user.';
      } else if (statusCode == 404) {
        _loginErrorType = LoginError.notFound;
        _errorMessage = 'User not found. Please contact support.';
      } else if (statusCode == 500) {
        _loginErrorType = LoginError.serverError;
        _errorMessage = 'Server error. Please try again later.';
      } else {
        _loginErrorType = LoginError.networkError;
        _errorMessage = 'Network error: ${e.message}';
      }
      
      print('❌ Login Error: Status $statusCode - $_errorMessage');
      _isLoading = false;
      notifyListeners();
      return false;
      
    } catch (e) {
      _loginErrorType = LoginError.serverError;
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Check if the user is authorized/selected
  bool _isUserAuthorized(Map<String, dynamic> userData) {
    // Method 1: Check user type/role from API response
    String userType = userData['type'] ?? '';
    String userStatus = userData['status'] ?? '';
    
    // Only allow specific user types
    List<String> allowedTypes = ['ADMIN', 'VERIFIED', 'PREMIUM', 'AUTHORIZED'];
    
    if (allowedTypes.contains(userType.toUpperCase())) {
      return true;
    }
    
    // Method 2: Check against a local list of authorized emails
    // (Useful for testing or small user bases)
    List<String> authorizedEmails = [
      'mhrzn4401@gmail.com',
      'admin@example.com',
      // Add other authorized emails
    ];
    
    String email = userData['email'] ?? '';
    if (authorizedEmails.contains(email)) {
      return true;
    }
    
    // Method 3: Check specific flags in the response
    if (userData['isAuthorized'] == true ||
        userData['isVerified'] == true ||
        userData['accessLevel'] == 'full') {
      return true;
    }
    
    return false;
  }
  
  Future<void> _saveUserToStorage(UserProfile user) async {
    final prefs = await SharedPreferences.getInstance();
    String userJsonString = jsonEncode(user.toJson());
    await prefs.setString(_userStorageKey, userJsonString);
  }
  
  Future<void> loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? userJsonString = prefs.getString(_userStorageKey);
      
      if (userJsonString != null) {
        Map<String, dynamic> userMap = jsonDecode(userJsonString);
        _currentUser = UserProfile.fromJson(userMap);
        
        // Re-verify authorization when loading from storage
        if (!isAuthorizedUser) {
          print('⚠️ Stored user is no longer authorized');
          await logout(); // Clear unauthorized user
        } else {
          print('✅ Authorized user loaded: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      print('❌ Error loading user: $e');
    }
    notifyListeners();
  }
  
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userStorageKey);
    await prefs.remove('@Token');
    _loginErrorType = LoginError.none;
    _errorMessage = null;
    notifyListeners();
  }
  
  Future<void> refreshUserProfile() async {
    if (_currentUser != null) {
      await continueWithEmail(_currentUser!.email);
    }
  }
}
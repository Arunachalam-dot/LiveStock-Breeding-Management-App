import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_config.dart';
import '../models/user_profile_model.dart';

class ProfileService {
  static const String _tokenKey = 'auth_token';
  static const String _roleKey = 'user_role';

  // Singleton pattern (optional but good for managing tokens across screens)
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal();

  http.Client _client = http.Client();

  /// Helper for testing to inject mock client
  void setClient(http.Client client) {
    _client = client;
  }

  String? _token;

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    return _token;
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all preferences on logout
  }

  /// Helper to check if response is 401 and handle accordingly
  void _handle401(http.Response response) {
    if (response.statusCode == 401) {
      // Clear token immediately
      logout();
      throw UnauthorizedException('Session expired. Please login again.');
    }
<<<<<<< HEAD
  }

  /// Helper to check if response is 403 ACCOUNT_REVOKED
  void _handleRevoked(http.Response response) {
    if (response.statusCode == 403) {
      try {
        final jsonData = json.decode(response.body);
        if (jsonData['code'] == 'ACCOUNT_REVOKED') {
          throw AccountRevokedException(
            jsonData['revocation_reason'] ?? 'Your account access has been revoked.',
          );
        }
      } catch (e) {
        if (e is AccountRevokedException) rethrow;
      }
    }
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d
  }

  /* Helper to add auth header */
  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /* 1. Check if profile exists */
  Future<AuthResponse> checkProfileExists(String mobile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/check-exists/');
    print(json.encode({'mobile': '+91 $mobile'}));
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'mobile': '+91 $mobile'}),
    );
    if (response.statusCode == 200) {
      return AuthResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to check profile: ${response.body}');
    }
  }

  /* Check if registered/VCI number already exists */
  Future<bool> checkRegisteredNumberExists(String registeredNumber) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/check-exists/');
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'registered_number': registeredNumber}),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data']?['exists'] ?? false;
    }
    return false;
  }

  /* 2. Login with Mobile */
  Future<AuthResponse> loginWithMobile(String mobile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/login-mobile/');
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'mobile': '+91 $mobile'}),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(json.decode(response.body));
      if (authResponse.token != null) {
        await _saveToken(authResponse.token!);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_roleKey, authResponse.role);
      }
      return authResponse;
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  /* 3. Create Profile */
  Future<AuthResponse> createProfile(UserProfile profile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/');
    final requestBody = json.encode(profile.toCreateJson());
    debugPrint('PROFILE_CREATE_REQUEST: $requestBody');

    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: requestBody,
    );

    debugPrint('PROFILE_CREATE_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode == 201) {
      final authResponse = AuthResponse.fromJson(json.decode(response.body));
      if (authResponse.token != null) {
        await _saveToken(authResponse.token!);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_roleKey, authResponse.role);
      }
      return authResponse;
    } else {
      throw Exception('Failed to create profile: ${response.body}');
    }
  }

  /* 4. Get Current Profile */
  Future<UserProfile> getProfile() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/me/');
    final headers = await _getHeaders();
    debugPrint('PROFILE_GET_REQUEST: $url');

    final response = await _client.get(url, headers: headers);

    debugPrint('PROFILE_GET_RESPONSE: ${headers} - ${response.body}');

    // Check for 401 first
    _handle401(response);
<<<<<<< HEAD
    // Check for 403 ACCOUNT_REVOKED
    _handleRevoked(response);
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

    if (response.statusCode == 200) {
      // The response structure for GET /me is { success: true, data: { ...fields... } }
      // AuthResponse parser expects { data: { profile: ... } } which might match or mismatch depending on API consistency.
      // Based on USER_REQUEST: GET /me returns { data: { id... } } directly inside data, NOT nested in profile.
      // Let's handle it manually here to be safe.
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        return UserProfile.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to fetch profile: ${jsonResponse['message']}');
      }
    } else {
       throw Exception('Failed to fetch profile (Status ${response.statusCode})');
    }
  }

  /* 5. Update Profile */
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/me/');
    final headers = await _getHeaders();

    // We only send fields that are not null or we want to update.
    // For simplicity, we send the create json which has editable fields.
    final requestBody = json.encode(profile.toCreateJson());
    debugPrint('PROFILE_UPDATE_REQUEST: $requestBody');

    final response = await _client.put(
      url,
      headers: headers,
      body: requestBody,
    );

    debugPrint('PROFILE_UPDATE_RESPONSE: ${response.statusCode} - ${response.body}');

    // Check for 401 first
    _handle401(response);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
         // Update response usually returns the updated profile
         return UserProfile.fromJson(jsonResponse['data']);
      } else {
         throw Exception('Failed to update profile: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to update profile');
    }
  }
  /* 6. Upload Image */
  Future<String> uploadProfileImage(XFile imageFile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/upload');
    final request = http.MultipartRequest('POST', url);

    // Read bytes for universal compatibility (Web + Mobile)
    final bytes = await imageFile.readAsBytes();
    final file = http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: imageFile.name,
    );

    request.files.add(file);

    final response = await request.send();
    final responseData = await response.stream.bytesToString();
    final jsonResponse = json.decode(responseData);

    if (response.statusCode == 200 && jsonResponse['success'] == true) {
      // Backend returns { success: true, data: { url: "..." } }
      return jsonResponse['data']['url'];
    } else {
      throw Exception('Failed to upload image: ${jsonResponse['message'] ?? response.reasonPhrase}');
    }
  }

  /* 7. Delete Profile */
  Future<bool> deleteProfile() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/me/');
    final headers = await _getHeaders();

    debugPrint('PROFILE_DELETE_REQUEST: $url');

    final response = await _client.delete(url, headers: headers);

    debugPrint('PROFILE_DELETE_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['success'] == true;
    } else {
      throw Exception('Failed to delete account (Status ${response.statusCode})');
    }
  }

  /* 8. Get Profile Stats */
  Future<Map<String, dynamic>> getProfileStats(String profileId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/$profileId/stats');
    final headers = await _getHeaders();
    debugPrint('PROFILE_STATS_GET_REQUEST: $url');

    final response = await _client.get(url, headers: headers);

    debugPrint('PROFILE_STATS_GET_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        return jsonResponse['data'];
      } else {
        throw Exception('Failed to fetch stats: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to fetch stats (Status ${response.statusCode})');
    }
  }

  /* 10. Send OTP */
  Future<bool> sendOtp(String mobile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/send-otp');
    debugPrint('AUTH_SEND_OTP_REQUEST: $url');
    debugPrint('AUTH_SEND_OTP_BODY: {"mobile": "+91 $mobile"}');

    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'mobile': '+91 $mobile'}),
    );

    debugPrint('AUTH_SEND_OTP_RESPONSE: ${response.statusCode} - ${response.body}');
    
    if (response.statusCode == 200) {
      return true;
    } else {
      final jsonResponse = json.decode(response.body);
      throw Exception(jsonResponse['message'] ?? 'Failed to send OTP');
    }
  }

  /* 11. Verify OTP */
  Future<AuthResponse> verifyOtp(String mobile, String otp) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/verify-otp');
    debugPrint('AUTH_VERIFY_OTP_REQUEST: $url');
    
    final requestBody = json.encode({
      'mobile': '+91 $mobile',
      'otp': otp
    });
    debugPrint('AUTH_VERIFY_OTP_BODY: $requestBody');

    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: requestBody,
    );

    debugPrint('AUTH_VERIFY_OTP_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        final token = jsonResponse['token'];
        // Backend returns "user" object, needed for AuthResponse
        // We might need to map it. 
        // Let's assume AuthResponse.fromJson expects the standard structure or we handle it.
        // If the structure is different (e.g., flat token, user object), we map it here.
        
        // Constructing AuthResponse manually if strictly needed or relying on parsing:
        // The backend response is: { success: true, token: "...", user: { ... }, is_existing_user: true }
        
        // We need to match this to AuthResponse structure. 
        // If AuthResponse has `token`, `role` (inside user?), `exists`.
        
        // Let's look at AuthResponse model first? keeping it generic for now based on context.
        // Assuming AuthResponse has a fromJson that can handle this or we adapt.
        
        // ADAPTER LOGIC:
        final user = jsonResponse['user'];
        final role = user != null ? user['role'] : null;
        
        // Persist session if token exists
        if (token != null) {
          await _saveToken(token);
          if (role != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_roleKey, role);
          }
        }
        
        return AuthResponse.fromJson(jsonResponse);
      } else {
         throw Exception(jsonResponse['message'] ?? 'OTP Verification failed');
      }
    } else {
      throw Exception('Failed to verify OTP (Status ${response.statusCode})');
    }
  }

  /* 9. Acknowledge Approval Notification */
  Future<void> acknowledgeNotification() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/profile/acknowledge-approval');
    final headers = await _getHeaders();
    debugPrint('PROFILE_ACKNOWLEDGE_REQUEST: $url');

    final response = await _client.post(url, headers: headers);

    debugPrint('PROFILE_ACKNOWLEDGE_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] != true) {
        throw Exception('Failed to acknowledge: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to acknowledge notification (Status ${response.statusCode})');
    }
  }
}

/// Custom exception for unauthorized/401 errors
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
<<<<<<< HEAD

/// Custom exception for revoked accounts (403 ACCOUNT_REVOKED)
class AccountRevokedException implements Exception {
  final String reason;
  AccountRevokedException(this.reason);

  @override
  String toString() => reason;
}
=======
>>>>>>> de75ad606949177d40f3e4b5c68ba15b4d80d69d

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_config.dart';

class NotificationApiService {
  static const String _tokenKey = 'auth_token';
  final http.Client _client = http.Client();

  /// Helper to get the auth token from SharedPreferences
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Helper to get headers with Bearer token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Helper to get the current device's FCM token
  Future<String?> getFCMToken() async {
    try {
      // Ensure permissions are requested
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  /// 1. Store Reminder (Schedule for the future)
  /// deadlineDate should be in YYYY-MM-DD format
  Future<bool> saveDailyReminder({
    required String title,
    required String body,
    required DateTime deadlineDate,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/notifications/remind');
    print('[NotificationService] Request URL: $url');

    final fcmToken = await getFCMToken();
    if (fcmToken == null) {
      print('[NotificationService] Error: FCM Token is null. Cannot send reminder.');
      return false;
    }
    print('[NotificationService] FCM Token retrieved: ${fcmToken.substring(0, 10)}...');

    // Format date as YYYY-MM-DD
    final formattedDate = 
        "${deadlineDate.year}-${deadlineDate.month.toString().padLeft(2, '0')}-${deadlineDate.day.toString().padLeft(2, '0')}";

    final headers = await _getHeaders();
    final requestBody = json.encode({
      'fcmToken': fcmToken,
      'messageTitle': title,
      'messageBody': body,
      'deadlineDate': formattedDate,
    });

    print('[NotificationService] Sending Reminder Request:');
    print(' - Headers: $headers');
    print(' - Body: $requestBody');

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: requestBody,
      );

      print('[NotificationService] Response Status: ${response.statusCode}');
      print('[NotificationService] Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('[NotificationService] Failed to save reminder. Status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('[NotificationService] Exception during saveDailyReminder: $e');
      return false;
    }
  }

  /// 2. Send Instant Notification (FE to BE request)
  Future<bool> sendInstantNotification({
    required String title,
    required String body,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/notifications/send-instant');
    print('[NotificationService] Request URL: $url');

    final fcmToken = await getFCMToken();
    if (fcmToken == null) {
      print('[NotificationService] Error: FCM Token is null. Cannot send instant notification.');
      return false;
    }
    print('[NotificationService] FCM Token retrieved: ${fcmToken.substring(0, 10)}...');

    final headers = await _getHeaders();
    final requestBody = json.encode({
      'fcmToken': fcmToken,
      'messageTitle': title,
      'messageBody': body,
    });

    print('[NotificationService] Sending Instant Notification Request:');
    print(' - Headers: $headers');
    print(' - Body: $requestBody');

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: requestBody,
      );

      print('[NotificationService] Response Status: ${response.statusCode}');
      print('[NotificationService] Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('[NotificationService] Failed to send instant notification. Status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('[NotificationService] Exception during sendInstantNotification: $e');
      return false;
    }
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';
import 'package:thara/models/user_profile_model.dart';
import 'package:thara/services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({}); // Mock SharedPreferences

  group('ProfileService Tests', () {
    test('checkProfileExists returns true when profile exists', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/profile/check-exists')) {
          return http.Response(json.encode({
            "success": true,
            "data": {
              "exists": true,
              "profile": {
                "id": "123",
                "display_name": "Test User",
                "first_name": "Test",
                "last_name": "User",
                "email": "test@example.com",
                "mobile": "1234567890"
              }
            }
          }), 200);
        }
        return http.Response('Not Found', 404);
      });

      ProfileService().setClient(mockClient);
      final response = await ProfileService().checkProfileExists('1234567890');
      
      expect(response.exists, true);
      expect(response.profile?.displayName, 'Test User');
    });

    test('loginWithMobile saves token on success', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/profile/login-mobile')) {
          return http.Response(json.encode({
            "success": true,
            "message": "Login successful",
            "data": {
              "profile": {
                "id": "123",
                "display_name": "Test User",
                "first_name": "Test",
                "last_name": "User",
                "email": "test@example.com",
                "mobile": "1234567890"
              },
              "token": "fake-jwt-token"
            }
          }), 200);
        }
        return http.Response('Not Found', 404);
      });

      ProfileService().setClient(mockClient);
      final response = await ProfileService().loginWithMobile('1234567890');
      
      expect(response.token, 'fake-jwt-token');
      
      // Verify token is saved
      final savedToken = await ProfileService().getToken();
      expect(savedToken, 'fake-jwt-token');
    });

    test('createProfile sends correct data and saves token', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/profile') && request.method == 'POST') {
          final body = json.decode(request.body);
          if (body['display_name'] == 'New User') {
             return http.Response(json.encode({
              "success": true,
              "message": "Profile created successfully",
              "data": {
                "profile": {
                  "id": "456",
                  "display_name": "New User",
                  "first_name": "New",
                  "last_name": "User",
                  "email": "new@example.com",
                  "mobile": "0987654321"
                },
                "token": "new-jwt-token"
              }
            }), 201);
          }
        }
        return http.Response('Bad Request', 400);
      });

      ProfileService().setClient(mockClient);
      
      final newUser = UserProfile(
        id: '',
        displayName: 'New User',
        firstName: 'New',
        lastName: 'User',
        email: 'new@example.com',
        mobile: '0987654321',
      );

      final response = await ProfileService().createProfile(newUser);
      
      expect(response.token, 'new-jwt-token');
      expect(response.profile?.id, '456');

      final savedToken = await ProfileService().getToken();
      expect(savedToken, 'new-jwt-token');
    });
  });
}

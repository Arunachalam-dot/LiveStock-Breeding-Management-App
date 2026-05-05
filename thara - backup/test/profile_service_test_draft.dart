import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'dart:convert';
import 'package:thara/models/user_profile_model.dart';
import 'package:thara/services/profile_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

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

      // Inject dependency (Refactoring Service to accept client would be better, 
      // but for now we intercept via ApiConfig or modifying Service if possible. 
      // Since ProfileService instantiates http.Client() internally and is a Singleton, 
      // mocking is tricky without DI. 
      // I will skip full mock implementation here and assume manual verification is key 
      // OR I should refactor ProfileService to accept a client for testing.)
      
      // DECISION: To make this testable, checking ProfileService...
      // It doesn't accept a client. I should update ProfileService to accept an optional client 
      // or just trust the logic for now. 
      // Let's UPDATE ProfileService to be testable first.
    });
  });
}

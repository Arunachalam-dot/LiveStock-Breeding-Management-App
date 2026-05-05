import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_config.dart';
import '../models/ai_schedule_model.dart';
import 'profile_service.dart';

class AdminService {
  final http.Client _client = http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final token = await ProfileService().getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Dashboard ---

  Future<Map<String, dynamic>> getDashboardStats() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/dashboard-stats');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['data'];
    } else {
      throw Exception('Failed to load dashboard stats'); 
    }
  }

  // --- Accounts Approval ---

  Future<List<Map<String, dynamic>>> getPendingApprovals() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/pending-approvals');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load pending approvals');
    }
  }

  Future<Map<String, dynamic>> getPendingApprovalDetail(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/pending-approvals/$id');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['data'];
    } else {
      throw Exception('Failed to load user details');
    }
  }

  Future<void> approveUser(String userId, String action, {String? rejectionReason}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/approve-user');
    final Map<String, dynamic> body = {'user_id': userId, 'action': action};
    if ((action == 'reject' || action == 'revoke') && rejectionReason != null) {
      body['rejection_reason'] = rejectionReason;
    }

    final headers = await _getHeaders();
    debugPrint('ADMIN_ApproveUser_URL: $url');
    debugPrint('ADMIN_ApproveUser_HEADERS: $headers');
    debugPrint('ADMIN_ApproveUser_BODY: ${json.encode(body)}');

    final response = await _client.post(
      url,
      headers: headers,
      body: json.encode(body),
    );
    debugPrint('ADMIN_ApproveUser_RESPONSE: ${headers} - ${url}');

    debugPrint('ADMIN_ApproveUser_RESPONSE: ${response.statusCode} - ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to $action user');
    }
  }

  // --- Active & Revoked Users ---

  Future<List<Map<String, dynamic>>> getActiveUsers() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/active-users');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load active users');
    }
  }

  Future<List<Map<String, dynamic>>> getRevokedUsers() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/revoked-users');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load revoked users');
    }
  }

  Future<void> revokeUser(String userId, String reason) async {
    await approveUser(userId, 'revoke', rejectionReason: reason);
  }

  Future<void> reapproveUser(String userId) async {
    await approveUser(userId, 'reapprove');
  }

  // --- Master Data: Species & Breeds ---

  Future<List<Map<String, dynamic>>> getSpecies() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/species');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load species');
    }
  }

  Future<String> addSpecies(String name) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/species');
    final response = await _client.post(
      url,
      headers: await _getHeaders(),
      body: json.encode({'name': name}),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        // Assuming the API returns the created object or ID. 
        // If the example payload post doesn't show return, we assume success.
        // But for adding breeds, we might need the ID if it was just created.
        return jsonResponse['data']?['id'] ?? ''; 
    } else {
      throw Exception('Failed to add species');
    }
  }

  Future<void> updateSpecies(String id, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/species/$id');
    final response = await _client.put(
      url,
      headers: await _getHeaders(),
      body: json.encode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update species');
    }
  }

  Future<void> deleteSpecies(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/species/$id');
    final response = await _client.delete(url, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to delete species');
    }
  }

  Future<void> addBreed(String speciesId, String name) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/species/$speciesId/breed');
    final response = await _client.post(
      url,
      headers: await _getHeaders(),
      body: json.encode({'name': name}),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to add breed');
    }
  }

  Future<void> updateBreed(String id, String name) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/breed/$id');
    final response = await _client.put(
      url,
      headers: await _getHeaders(),
      body: json.encode({'name': name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update breed');
    }
  }

  Future<void> deleteBreed(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/breed/$id');
    final response = await _client.delete(url, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to delete breed');
    }
  }

  // --- Master Data: Calving Period ---

  Future<List<Map<String, dynamic>>> getCalvingPeriods() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/calving-periods');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load calving periods');
    }
  }

  Future<void> addCalvingPeriod(Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/calving-periods');
    final response = await _client.post(
      url,
      headers: await _getHeaders(),
      body: json.encode(data),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to add calving period');
    }
  }

  Future<void> updateCalvingPeriod(String id, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/calving-periods/$id');
    final response = await _client.put(
      url,
      headers: await _getHeaders(),
      body: json.encode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update calving period');
    }
  }

  Future<void> deleteCalvingPeriod(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/calving-periods/$id');
    final response = await _client.delete(url, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to delete calving period');
    }
  }

  // --- Master Data: Straw Types ---

  Future<List<Map<String, dynamic>>> getStrawTypes() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/straw-types');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load straw types');
    }
  }

  Future<void> addStrawType(Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/straw-types');
    final response = await _client.post(
      url,
      headers: await _getHeaders(),
      body: json.encode(data),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to add straw type');
    }
  }

  Future<void> updateStrawType(String id, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/straw-types/$id');
    final response = await _client.put(
      url,
      headers: await _getHeaders(),
      body: json.encode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update straw type');
    }
  }

  Future<void> deleteStrawType(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/master/straw-types/$id');
    final response = await _client.delete(url, headers: await _getHeaders());
    if (response.statusCode != 200) {
      throw Exception('Failed to delete straw type');
    }
  }

  // --- Overall Data ---

  Future<List<Map<String, dynamic>>> getOverallDoctors() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/overall/doctors');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load overall doctors');
    }
  }

  Future<List<Map<String, dynamic>>> getOverallAnimals() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/overall/animals');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load overall animals');
    }
  }

  Future<List<Map<String, dynamic>>> getOverallFarmers() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/overall/farmers');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return List<Map<String, dynamic>>.from(jsonResponse['data']);
    } else {
      throw Exception('Failed to load overall farmers');
    }
  }
  // --- AI Settings ---

  Future<Map<String, dynamic>> getAISettings() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/ai-settings');
    final response = await _client.get(url, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      return jsonResponse['data'] ?? {};
    } else {
      throw Exception('Failed to load AI settings');
    }
  }

  Future<void> updateAISettings(Map<String, dynamic> settings) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/ai-settings');
    final response = await _client.put(
      url,
      headers: await _getHeaders(),
      body: json.encode(settings),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update AI settings');
    }
  }

  Future<List<AISchedule>> getAISchedules({String? profileId}) async {
    final urlString = '${ApiConfig.baseUrl}/ai/schedules';
    final uri = Uri.parse(urlString).replace(queryParameters: {
      if (profileId != null) 'profile_id': profileId,
    });
    
    final response = await _client.get(uri, headers: await _getHeaders());

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List list = jsonResponse['data'] ?? [];
      return list.map((e) => AISchedule.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load AI schedules');
    }
  }

}

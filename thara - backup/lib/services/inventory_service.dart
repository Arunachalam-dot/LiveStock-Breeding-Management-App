import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_config.dart';
import '../models/inventory_model.dart';
import '../models/inventory_log_model.dart';
import 'profile_service.dart';

class InventoryService {
  final http.Client client;

  InventoryService({http.Client? client}) : client = client ?? http.Client();

  /// Helper to add auth header
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
  Future<List<InventoryItem>> getInventory() async {
    // Fetch current user's profile ID
    final profile = await ProfileService().getProfile();
    final profileId = profile.id;

    final url = Uri.parse('${ApiConfig.baseUrl}/inventory?profile_id=$profileId');
    final headers = await _getHeaders();
    final response = await client.get(url, headers: headers);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => InventoryItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load inventory: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to load inventory');
    }
  }

  Future<bool> addInventory(InventoryItem item) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/inventory');
    final headers = await _getHeaders();
    final response = await client.post(
      url,
      headers: headers,
      body: json.encode(item.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
       return true;
    } else {
      throw Exception('Failed to add inventory item');
    }
  }

  Future<bool> updateInventory(int id, InventoryItem item) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/inventory/$id');
    final headers = await _getHeaders();
    final response = await client.put(
      url,
      headers: headers,
      body: json.encode(item.toJson()),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to update inventory item');
    }
  }

  Future<bool> deleteInventory(int id) async {
    print('=== DELETE INVENTORY DEBUG ===');
    print('Deleting inventory item with ID: $id');

    final url = Uri.parse('${ApiConfig.baseUrl}/inventory/$id');
    print('DELETE URL: $url');

    final headers = await _getHeaders();
    print('Request Headers: $headers');

    final response = await client.delete(url, headers: headers);

    print('Response Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('Response Headers: ${response.headers}');

    if (response.statusCode == 200 || response.statusCode == 204) {
      print('✅ Delete successful (Status: ${response.statusCode})');
      // Check if response has body
      if (response.body.isNotEmpty) {
        try {
          final jsonResponse = json.decode(response.body);
          print('Parsed JSON Response: $jsonResponse');
          if (jsonResponse['success'] == true || jsonResponse['success'] == null) {
            print('✅ Delete confirmed by response body');
            return true;
          } else {
            print('❌ Delete failed according to response body');
            throw Exception('Failed to delete: ${jsonResponse['message'] ?? 'Unknown error'}');
          }
        } catch (e) {
          print('⚠️ JSON parsing error but status is success: $e');
          // If JSON parsing fails but status is 200/204, consider it success
          return true;
        }
      }
      print('✅ Delete successful (empty response body)');
      return true;
    } else {
      print('❌ Delete failed with status: ${response.statusCode}');
      // Try to extract error message from response
      try {
        final jsonResponse = json.decode(response.body);
        print('Error response JSON: $jsonResponse');
        throw Exception('Failed to delete: ${jsonResponse['message'] ?? 'Status code: ${response.statusCode}'}');
      } catch (e) {
        print('Error parsing error response: $e');
        throw Exception('Failed to delete inventory item (Status: ${response.statusCode})');
      }
    }
  }

  /// Add quantity to an existing inventory item
  /// This increments the existing quantity instead of replacing it
  Future<InventoryItem> addQuantityToInventory(int id, int quantityToAdd, {String? notes}) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/inventory/$id/add-quantity');
    final headers = await _getHeaders();
    final response = await client.patch(
      url,
      headers: headers,
      body: json.encode({
        'quantity_to_add': quantityToAdd,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        return InventoryItem.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to add quantity: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to add quantity to inventory item');
    }
  }

  /// Get all inventory change logs for the current user
  Future<List<InventoryLog>> getInventoryLogs({
    int? inventoryItemId,
    String? actionType,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 50,
    int offset = 0,
  }) async {
    final queryParams = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };

    if (inventoryItemId != null) {
      queryParams['inventory_item_id'] = inventoryItemId.toString();
    }
    if (actionType != null) {
      queryParams['action_type'] = actionType;
    }
    if (startDate != null) {
      queryParams['start_date'] = startDate.toIso8601String();
    }
    if (endDate != null) {
      queryParams['end_date'] = endDate.toIso8601String();
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/inventory/logs').replace(queryParameters: queryParams);
    final headers = await _getHeaders();
    final response = await client.get(url, headers: headers);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => InventoryLog.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load inventory logs: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to load inventory logs');
    }
  }

  /// Get change logs for a specific inventory item
  Future<List<InventoryLog>> getInventoryItemLogs(int inventoryItemId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/inventory/$inventoryItemId/logs');
    final headers = await _getHeaders();
    final response = await client.get(url, headers: headers);

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true) {
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => InventoryLog.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load item logs: ${jsonResponse['message']}');
      }
    } else {
      throw Exception('Failed to load item logs');
    }
  }
}

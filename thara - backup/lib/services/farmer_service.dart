import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_config.dart';
import '../models/farmer_models.dart';
import 'profile_service.dart';

/// Service for Farmer API operations
class FarmerService {
  static final FarmerService _instance = FarmerService._internal();
  factory FarmerService() => _instance;
  FarmerService._internal();

  http.Client _client = http.Client();

  /// Helper for testing to inject mock client
  void setClient(http.Client client) {
    _client = client;
  }

  /* Helper to add auth header */
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  String? _stripUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (!url.startsWith('http')) return url;
    try {
      final uri = Uri.parse(url);
      String path = uri.path;
      if (path.startsWith('/')) {
        path = path.substring(1);
      }
      return path;
    } catch (e) {
      return url;
    }
  }


  /// Get all farmers with their animals
  /// Get all farmers with their animals
  Future<List<Farmer>> getAllFarmers({
    String? sort,
    String? species,
    String? search,
  }) async {
    var urlString = '${ApiConfig.baseUrl}/farmers';
    final queryParams = <String>[];
    
    if (sort != null) queryParams.add('sort=$sort');
    if (species != null) queryParams.add('species=$species');
    if (search != null) queryParams.add('search=$search');
    
    if (queryParams.isNotEmpty) {
      urlString += '?${queryParams.join('&')}';
    }

    final url = Uri.parse(urlString);
    debugPrint('[FarmerService] GET $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        url,
        headers: headers,
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true) {
          final List<dynamic> farmersData = jsonData['data'] ?? [];
          debugPrint('[FarmerService] Loaded ${farmersData.length} farmers');
          
          return farmersData
              .map((farmerJson) => Farmer.fromJson(farmerJson))
              .toList();
        } else {
          throw Exception('API returned success: false');
        }
      } else {
        throw Exception('Failed to load farmers: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('[FarmerService] Error fetching farmers: $e');
      rethrow;
    }
  }

  /// Get all animals across all farmers
  /// Get all animals across all farmers
  Future<List<Animal>> getAllAnimals({
    String? sort,
    String? species,
    String? search,
  }) async {
    var urlString = '${ApiConfig.baseUrl}/animals';
    final queryParams = <String>[];
    
    if (sort != null) queryParams.add('sort=$sort');
    if (species != null) queryParams.add('species=$species');
    if (search != null) queryParams.add('search=$search');
    
    if (queryParams.isNotEmpty) {
      urlString += '?${queryParams.join('&')}';
    }

    final url = Uri.parse(urlString);
    debugPrint('[FarmerService] GET $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        url,
        headers: headers,
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true) {
          final List<dynamic> animalsData = jsonData['data'] ?? [];
          debugPrint('[FarmerService] Loaded ${animalsData.length} animals');
          return animalsData
              .map((animalJson) => Animal.fromJson(animalJson))
              .toList();
        } else {
          throw Exception('API returned success: false');
        }
      } else {
        throw Exception('Failed to load animals: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('[FarmerService] Error fetching animals: $e');
      rethrow;
    }
  }

  /// Get a single farmer by ID with their animals
  Future<Farmer> getFarmerById(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/farmers/$id');
    debugPrint('[FarmerService] GET $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.get(
        url,
        headers: headers,
      );

      debugPrint('[FarmerService] Response status: ${json.decode(response.body)}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true) {
          return Farmer.fromJson(jsonData['data']);
        } else {
          throw Exception('API returned success: false');
        }
      } else {
        throw Exception('Failed to load farmer: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('[FarmerService] Error fetching farmer: $e');
      rethrow;
    }
  }

  /// Create a new farmer with animals
  Future<Farmer> createFarmer({
    required String ownerName,
    required String mobile,
    String? email,
    String? address,
    String? whatsappMobile,
    List<Map<String, dynamic>>? animals,
    String? image,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/farmers/');
    
    debugPrint('[FarmerService] createFarmer - image URL: $image');

    final body = {
      'owner_name': ownerName,
      'mobile': mobile,
      if (email != null && email.isNotEmpty) 'email': email,
      if (address != null && address.isNotEmpty) 'address': address,
      if (whatsappMobile != null && whatsappMobile.isNotEmpty) 'whatsapp_mobile': whatsappMobile,
      if (image != null && image.isNotEmpty) 'farmer_photo': _stripUrl(image),
      'animals': animals?.map((a) {
        if (a.containsKey('animal_photo')) {
          a['animal_photo'] = _stripUrl(a['animal_photo']);
        }
        return a;
      }).toList() ?? [],
    };


    debugPrint('[FarmerService] POST $url');
    debugPrint('[FarmerService] Body: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Farmer.fromJson(jsonData['data']);
        } else {
          throw jsonData['message'] ?? 'API returned success: false';
        }
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to create farmer: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error creating farmer: $e');
      rethrow;
    }
  }

  /// Add an animal to an existing farmer
  Future<Animal> addAnimal({
    required String farmerId,
    required    String? species,
    String? name,
    String? petId,
    String? animalId,
    String? milkYield,
    String? breed,
    String? notes,
    String? animalPhoto,
  }) async{
    final url = Uri.parse('${ApiConfig.baseUrl}/animals');
    
    debugPrint('[FarmerService] addAnimal - animalPhoto URL: $animalPhoto');

    final body = {
      'farmer_id': farmerId,
      if (species != null) 'species': species,
      if (name != null) 'name': name,
      if (petId != null) 'petId': petId,
      if (animalId != null) 'animalId': animalId,
      if (milkYield != null) 'milk_yield': milkYield,
      if (breed != null) 'breed': breed,
      if (notes != null) 'notes': notes,
      if (animalPhoto != null) 'animal_photo': _stripUrl(animalPhoto),
    };

    debugPrint('[FarmerService] POST $url');
    debugPrint('[FarmerService] Body: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Animal.fromJson(jsonData['data']);
        } else {
          throw jsonData['message'] ?? 'API returned success: false';
        }
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to add animal: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error adding animal: $e');
      rethrow;
    }
  }

  /// Upload an image to the backend
  Future<String> uploadImage(XFile imageFile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/upload'); // Using generic upload endpoint
    debugPrint('[FarmerService] POST FILE $url');

    try {
      final request = http.MultipartRequest('POST', url);
      
      // Read bytes for universal support (Web + Mobile)
      final bytes = await imageFile.readAsBytes();
      
      final file = http.MultipartFile.fromBytes(
        'file', // Assuming backend expects 'file' field
        bytes,
        filename: imageFile.name,
      );
      
      request.files.add(file);
      
      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        
        if (jsonData['success'] == true) {
          final data = jsonData['data'];
          if (data is Map && data.containsKey('url')) {
            return data['url'];
          } else if (jsonData.containsKey('url')) {
            return jsonData['url'];
          } else if (data is String) {
            return data;
          }
           throw 'API returned success but no URL found in response';
        } else {
          throw jsonData['message'] ?? 'API returned success: false';
        }
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to upload image: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error uploading image: $e');
      rethrow;
    }
  }

  /// Update an existing farmer
  Future<Farmer> updateFarmer({
    required String id,
    String? ownerName,
    String? mobile,
    String? email,
    String? address,
    String? whatsappMobile,
    bool clearWhatsapp = false,
    String? image,
    bool clearImage = false,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/farmers/$id');

    final body = {
      if (ownerName != null) 'owner_name': ownerName,
      if (mobile != null) 'mobile': mobile,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (whatsappMobile != null) 'whatsapp_mobile': whatsappMobile,
      if (clearWhatsapp) 'whatsapp_mobile': null,
      if (image != null) 'farmer_photo': _stripUrl(image),
      if (clearImage) 'farmer_photo': null,
    };

    debugPrint('[FarmerService] PUT $url');
    debugPrint('[FarmerService] Payload: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.put(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Farmer.fromJson(jsonData['data']);
        } else {
          throw jsonData['message'] ?? 'API returned success: false';
        }
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to update farmer: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error updating farmer: $e');
      rethrow;
    }
  }

  /// Delete a farmer
  Future<bool> deleteFarmer(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/farmers/$id');
    debugPrint('[FarmerService] DELETE $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.delete(
        url,
        headers: headers,
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to delete farmer: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error deleting farmer: $e');
      rethrow;
    }
  }

  /// Update an animal
  Future<Animal> updateAnimal({
    required String id,
    String? farmerId,
    String? species,
    String? name,
    String? petId,
    String? animalId,
    String? milkYield,
    String? breed,
    String? notes,
    String? animalPhoto,
    bool clearImage = false,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$id');
    
    final body = {
      if (farmerId != null) 'farmer_id': farmerId,
      if (species != null) 'species': species,
      if (name != null) 'name': name,
      if (petId != null) 'petId': petId,
      if (animalId != null) 'animal_id': animalId,
      if (milkYield != null) 'milk_yield': milkYield,
      if (breed != null) 'breed': breed,
      if (notes != null) 'notes': notes,
      if (animalPhoto != null) 'animal_photo': _stripUrl(animalPhoto),
      if (clearImage) 'animal_photo': null,
    };

    debugPrint('[FarmerService] PUT $url');
    debugPrint('[FarmerService] Payload: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.put(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          return Animal.fromJson(jsonData['data']);
        } else {
          throw jsonData['message'] ?? 'API returned success: false';
        }
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to update animal: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error updating animal: $e');
      rethrow;
    }
  }

  /// Add an AI record to an animal
  Future<AIRecord> addAIRecord(String animalId, AIRecord record) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$animalId/ai-records');
    
    // Fetch profile to get user_id
    final profile = await ProfileService().getProfile();
    
    final body = record.toJson();
    body['user_id'] = profile.id;

    debugPrint('[FarmerService] POST $url');
    debugPrint('[FarmerService] Body: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          return AIRecord.fromJson(jsonData['data'] as Map<String, dynamic>);
        } else {
          throw (jsonData is Map ? jsonData['message'] : null) ?? 'API returned failure';
        }
      } else {
        dynamic jsonData;
        try {
          jsonData = json.decode(response.body);
        } catch (_) {}
        throw (jsonData is Map ? jsonData['message'] : null) ?? 'Failed to add AI record: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error adding AI record: $e');
      rethrow;
    }
  }

  /// Update the status of an AI record
  Future<AIRecord> updateAIStatus(String aiId, String status) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/ai-records/$aiId');
    
    final body = {
      'status': status,
      'status_update_date': DateTime.now().toIso8601String(),
    };

    debugPrint('[FarmerService] PATCH $url');
    debugPrint('[FarmerService] Body: ${json.encode(body)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.patch(
        url,
        headers: headers,
        body: json.encode(body),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          return AIRecord.fromJson(jsonData['data'] as Map<String, dynamic>);
        } else {
          throw (jsonData is Map ? jsonData['message'] : null) ?? 'API returned failure';
        }
      } else {
        dynamic jsonData;
        try {
          jsonData = json.decode(response.body);
        } catch (_) {}
        throw (jsonData is Map ? jsonData['message'] : null) ?? 'Failed to update AI status: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error updating AI status: $e');
      rethrow;
    }
  }

  /// Get AI records for an animal
  Future<List<AIRecord>> getAIRecords(String animalId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$animalId/ai-records');
    debugPrint('[FarmerService] GET $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.get(url, headers: headers);

      debugPrint('[FarmerService] AI Records Status: ${response.statusCode}');
      debugPrint('[FarmerService] AI Records Response: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          final List list = jsonData['data'] ?? [];
          return list.map((e) => AIRecord.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('[FarmerService] Error fetching AI records: $e');
      return [];
    }
  }

  /// Add a treatment record to an animal
  Future<TreatmentRecord> addTreatmentRecord(String animalId, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$animalId/treatment-records');

    debugPrint('[FarmerService] POST $url');
    debugPrint('[FarmerService] Body: ${json.encode(data)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.post(
        url,
        headers: headers,
        body: json.encode(data),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      debugPrint('[FarmerService] Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          return TreatmentRecord.fromJson(jsonData['data'] as Map<String, dynamic>);
        } else {
          throw (jsonData is Map ? jsonData['message'] : null) ?? 'API returned failure';
        }
      } else {
        dynamic jsonData;
        try {
          jsonData = json.decode(response.body);
        } catch (_) {}
        throw (jsonData is Map ? jsonData['message'] : null) ?? 'Failed to add treatment record: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error adding treatment record: $e');
      rethrow;
    }
  }

  /// Get Treatment records for an animal
  Future<List<TreatmentRecord>> getTreatmentRecords(String animalId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$animalId/treatment-records');
    debugPrint('[FarmerService] GET $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.get(url, headers: headers);

      debugPrint('[FarmerService] Treatment Records Status: ${response.statusCode}');
      debugPrint('[FarmerService] Treatment Records Response: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          final List list = jsonData['data'] ?? [];
          return list.map((e) => TreatmentRecord.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('[FarmerService] Error fetching Treatment records: $e');
      return [];
    }
  }

  /// Update a treatment record
  Future<TreatmentRecord> updateTreatmentRecord(String treatmentId, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/treatment-records/$treatmentId');

    debugPrint('[FarmerService] PUT $url');
    debugPrint('[FarmerService] Body: ${json.encode(data)}');

    try {
      final headers = await _getHeaders();
      final response = await _client.put(
        url,
        headers: headers,
        body: json.encode(data),
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData is Map && jsonData['success'] == true) {
          return TreatmentRecord.fromJson(jsonData['data'] as Map<String, dynamic>);
        } else {
          throw (jsonData is Map ? jsonData['message'] : null) ?? 'API returned failure';
        }
      } else {
        dynamic jsonData;
        try { jsonData = json.decode(response.body); } catch (_) {}
        throw (jsonData is Map ? jsonData['message'] : null) ?? 'Failed to update treatment: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error updating treatment: $e');
      rethrow;
    }
  }

  /// Delete a treatment record
  Future<bool> deleteTreatmentRecord(String treatmentId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/treatment-records/$treatmentId');
    debugPrint('[FarmerService] DELETE $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.delete(url, headers: headers);

      debugPrint('[FarmerService] Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to delete treatment: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error deleting treatment: $e');
      rethrow;
    }
  }

  /// Delete an animal
  Future<bool> deleteAnimal(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/animals/$id');
    debugPrint('[FarmerService] DELETE $url');

    try {
      final headers = await _getHeaders();
      final response = await _client.delete(
        url,
        headers: headers,
      );

      debugPrint('[FarmerService] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final jsonData = json.decode(response.body);
        throw jsonData['message'] ?? 'Failed to delete animal: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('[FarmerService] Error deleting animal: $e');
      rethrow;
    }
  }
}

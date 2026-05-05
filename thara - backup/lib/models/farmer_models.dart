import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/api_config.dart';

// Farmer, Animal, AI Record, and Treatment Record models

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


/* ----------------------------------------------------
   AI RECORD MODEL
-----------------------------------------------------*/
class AIRecord {
  final String aiId;
  final String veterinarianName;
  final String veterinarianImage;
  final DateTime dateOfAI;
  final DateTime oestrusEndDate;
  final DateTime calvingStartDate;
  final DateTime endDate;
  final String status;
  
  // New fields for AI Details
  final bool? isPreviouslyInseminated;
  final DateTime? lastCalvingDate;
  final double? serviceFee;
  final String? strawType;
  final String? strawUsed;
  final String? dischargeNature; // Scanty, Good, Excess
  final String? aiExperience; // Easy, Difficult
  final int? diagnosisInterval; // 60, 90, 240, etc.
  final String? notes;
  final String? doctorName;
  final String? userId;
  final DateTime? statusUpdateDate; // When the status was last changed
  final DateTime? oestrusFromDate;
  final DateTime? oestrusToDate;
  final DateTime? calvingFromDate;
  final DateTime? calvingToDate;
  final DateTime? diagnosisDate;

  AIRecord({
    required this.aiId,
    required this.veterinarianName,
    required this.veterinarianImage,
    required this.dateOfAI,
    required this.oestrusEndDate,
    required this.calvingStartDate,
    required this.endDate,
    required this.status,
    this.isPreviouslyInseminated,
    this.lastCalvingDate,
    this.serviceFee,
    this.strawType,
    this.strawUsed,
    this.dischargeNature,
    this.aiExperience,
    this.diagnosisInterval,
    this.notes,
    this.doctorName,
    this.userId,
    this.statusUpdateDate,
    this.oestrusFromDate,
    this.oestrusToDate,
    this.calvingFromDate,
    this.calvingToDate,
    this.diagnosisDate,
  });

  factory AIRecord.fromJson(Map<String, dynamic> json) {
    try {
      return AIRecord(
        aiId: json['ai_id']?.toString() ?? json['aiId']?.toString() ?? json['id']?.toString() ?? '',
        veterinarianName: json['veterinarian_name']?.toString() ?? json['veterinarianName']?.toString() ?? json['doctor_name']?.toString() ?? '',
        veterinarianImage: json['veterinarian_image']?.toString() ?? json['veterinarianImage']?.toString() ?? '',
        dateOfAI: _parseSafeDate(json['date_of_ai'] ?? json['dateOfAI']),
        oestrusEndDate: _parseSafeDate(json['oestrus_to_date'] ?? json['oestrus_end_date'] ?? json['oestrusEndDate']),
        calvingStartDate: _parseSafeDate(json['calving_from_date'] ?? json['calving_start_date'] ?? json['calvingStartDate']),
        endDate: _parseSafeDate(json['calving_to_date'] ?? json['end_date'] ?? json['endDate']),
        status: json['status']?.toString() ?? '',
        isPreviouslyInseminated: json['is_previously_inseminated'] == true || json['isPreviouslyInseminated'] == true,
        lastCalvingDate: json['last_calving_date'] != null ? _parseSafeDate(json['last_calving_date']) : null,
        serviceFee: _parseSafeDouble(json['service_fee'] ?? json['serviceFee']),
        strawType: json['straw_type']?.toString() ?? json['strawType']?.toString(),
        strawUsed: json['straw_used']?.toString() ?? json['strawUsed']?.toString(),
        dischargeNature: json['discharge_nature']?.toString() ?? json['dischargeNature']?.toString(),
        aiExperience: json['ai_experience']?.toString() ?? json['aiExperience']?.toString(),
        diagnosisInterval: _parseSafeInt(json['diagnosis_interval'] ?? json['diagnosisInterval']),
        notes: json['notes']?.toString(),
        doctorName: json['doctor_name']?.toString() ?? json['doctorName']?.toString(),
        userId: json['user_id']?.toString() ?? json['userId']?.toString(),
        statusUpdateDate: json['status_update_date'] != null ? _parseSafeDate(json['status_update_date']) : null,
        oestrusFromDate: json['oestrus_from_date'] != null ? _parseSafeDate(json['oestrus_from_date']) : null,
        oestrusToDate: json['oestrus_to_date'] != null ? _parseSafeDate(json['oestrus_to_date']) : null,
        calvingFromDate: json['calving_from_date'] != null ? _parseSafeDate(json['calving_from_date']) : null,
        calvingToDate: json['calving_to_date'] != null ? _parseSafeDate(json['calving_to_date']) : null,
        diagnosisDate: json['diagnosis_date'] != null ? _parseSafeDate(json['diagnosis_date']) : null,
      );
    } catch (e, stack) {
      debugPrint('[AIRecord.fromJson] Error: $e\n$stack');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'ai_id': aiId,
      'aiId': aiId,
      'user_id': userId,
      'date_of_ai': dateOfAI.toIso8601String(),
      'oestrus_end_date': oestrusEndDate.toIso8601String(),
      'calving_start_date': calvingStartDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'status': status,
      'is_previously_inseminated': isPreviouslyInseminated,
      'last_calving_date': lastCalvingDate?.toIso8601String(),
      'service_fee': serviceFee,
      'straw_type': strawType,
      'straw_used': strawUsed,
      'discharge_nature': dischargeNature,
      'ai_experience': aiExperience,
      'diagnosis_interval': diagnosisInterval,
      'notes': notes,
      'doctor_name': doctorName,
      'status_update_date': statusUpdateDate?.toIso8601String(),
      'oestrus_from_date': oestrusFromDate?.toIso8601String(),
      'oestrus_to_date': oestrusToDate?.toIso8601String(),
      'calving_from_date': calvingFromDate?.toIso8601String(),
      'calving_to_date': calvingToDate?.toIso8601String(),
      'diagnosis_date': diagnosisDate?.toIso8601String(),
    };
  }

  static DateTime _parseSafeDate(dynamic date) {
    if (date == null) return DateTime.now();
    try {
      if (date is String) return DateTime.parse(date);
      if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
      return DateTime.now();
    } catch (e) {
      debugPrint('[AIRecord] Error parsing date: $date - $e');
      return DateTime.now();
    }
  }

  static double? _parseSafeDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _parseSafeInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

/* ----------------------------------------------------
   DRUG ENTRY MODEL (for Treatment)
-----------------------------------------------------*/
class DrugEntry {
  final String drugName;
  final double quantity;
  final String unit;

  DrugEntry({required this.drugName, required this.quantity, this.unit = 'ml'});

  factory DrugEntry.fromJson(Map<String, dynamic> json) {
    return DrugEntry(
      drugName: json['drug_name']?.toString() ?? '',
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toDouble()
          : double.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      unit: json['unit']?.toString() ?? 'ml',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'drug_name': drugName,
      'quantity': quantity,
      'unit': unit,
    };
  }
}

/* ----------------------------------------------------
   TREATMENT RECORD MODEL
-----------------------------------------------------*/
class TreatmentRecord {
  final String id;
  final DateTime treatmentDate;
  final String tentativeDiagnosis;
  final List<DrugEntry> drugs;
  final String notes;
  final String doctorName;
  final DateTime createdAt;

  TreatmentRecord({
    required this.id,
    required this.treatmentDate,
    required this.tentativeDiagnosis,
    required this.drugs,
    required this.notes,
    required this.doctorName,
    required this.createdAt,
  });

  factory TreatmentRecord.fromJson(Map<String, dynamic> json) {
    try {
      final drugsList = json['drugs'];
      List<DrugEntry> parsedDrugs = [];
      if (drugsList is List) {
        parsedDrugs = drugsList
            .map((e) => DrugEntry.fromJson(e is Map<String, dynamic> ? e : {}))
            .toList();
      }

      return TreatmentRecord(
        id: json['id']?.toString() ?? '',
        treatmentDate: AIRecord._parseSafeDate(json['treatment_date'] ?? json['created_at']),
        tentativeDiagnosis: json['tentative_diagnosis']?.toString() ?? '',
        drugs: parsedDrugs,
        notes: json['notes']?.toString() ?? '',
        doctorName: json['doctor_name']?.toString() ?? '',
        createdAt: AIRecord._parseSafeDate(json['created_at']),
      );
    } catch (e) {
      debugPrint('[TreatmentRecord.fromJson] Error: $e');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'treatment_date': treatmentDate.toIso8601String(),
      'tentative_diagnosis': tentativeDiagnosis,
      'drugs': drugs.map((d) => d.toJson()).toList(),
      'notes': notes,
      'doctor_name': doctorName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/* ----------------------------------------------------
   ANIMAL MODEL (matches API response)
-----------------------------------------------------*/
class Animal {
  final String? id;
  final String? name; // Added Animal Name
  final String petId;
  final String species;
  final String? animalPhoto;
  final String? animalId;
  final String? notes;
  final String? farmerId;
  final String? ownerName; // Added for Animal List display
  final String? milkYield; // Added High, Medium, Low
  final String? breed; // Added dynamic breed
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // For UI compatibility - derived fields
  final List<AIRecord> aiRecords;
  final List<TreatmentRecord> treatmentRecords;

  Animal({
    this.id,
    this.name,
    required this.petId,
    required this.species,
    this.animalPhoto,
    this.animalId,
    this.notes,
    this.farmerId,
    this.ownerName,
    this.milkYield,
    this.breed,
    this.createdAt,
    this.updatedAt,
    this.aiRecords = const [],
    this.treatmentRecords = const [],
  });

  // Getter for tag (uses species)
  String get tag => species;

  factory Animal.fromJson(Map<String, dynamic> json) {
    final aiList = json['ai_records'] ?? json['aiRecords'] ?? [];
    final treatList = json['treatment_records'] ?? json['treatmentRecords'] ?? [];

    return Animal(
      id: json['id'],
      name: json['name'],
      petId: json['pet_id'] ?? json['petId'] ?? '',
      species: json['species'] ?? json['tag'] ?? '',
      animalPhoto: (json['animal_photo'] != null && !json['animal_photo'].toString().startsWith('http'))
          ? '${ApiConfig.imageBaseUrl}${json['animal_photo'].toString().startsWith('/') ? '' : '/'}${json['animal_photo']}'
          : json['animal_photo'],
      animalId: json['animal_id'],
      notes: json['notes'] ?? json['breed'],
      farmerId: json['farmer_id'],
      ownerName: json['owner_name'] ?? json['farmer']?['owner_name'],
      milkYield: json['milk_yield'],
      breed: json['breed'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      aiRecords: (aiList as List).map((e) => AIRecord.fromJson(e)).toList().cast<AIRecord>(),
      treatmentRecords: (treatList as List).map((e) => TreatmentRecord.fromJson(e)).toList().cast<TreatmentRecord>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      'pet_id': petId,
      'species': species,
      if (animalPhoto != null) 'animal_photo': _stripUrl(animalPhoto),
      if (animalId != null) 'animal_id': animalId,
      if (notes != null) 'notes': notes,
      if (farmerId != null) 'farmer_id': farmerId,
      if (milkYield != null) 'milk_yield': milkYield,
      if (breed != null) 'breed': breed,
    };
  }

  // For creating new animal via API
  Map<String, dynamic> toCreateJson() {
    return {
      if (name != null) 'name': name,
      if (petId.isNotEmpty) 'pet_id': petId,
      'species': species,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (animalId != null && animalId!.isNotEmpty) 'animal_id': animalId,
      if (animalPhoto != null && animalPhoto!.isNotEmpty) 'animal_photo': _stripUrl(animalPhoto),
      if (milkYield != null) 'milk_yield': milkYield,
      if (breed != null) 'breed': breed,
    };
  }
}

/* ----------------------------------------------------
   FARMER MODEL (matches API response)
-----------------------------------------------------*/
class Farmer {
  final String id;
  final String ownerName;
  final String mobile;
  final String? email;
  final String? address;
  final String? whatsappMobile;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<Animal> animals;

  // For UI compatibility
  final String? image;

  Farmer({
    required this.id,
    required this.ownerName,
    required this.mobile,
    this.email,
    this.address,
    this.whatsappMobile,
    this.createdAt,
    this.updatedAt,
    this.animals = const [],
    this.image,
  });

  // Getters for backward compatibility
  String get name => ownerName;
  String get phone => mobile;

  factory Farmer.fromJson(Map<String, dynamic> json) {
    final animalsList = json['animals'] ?? [];

    return Farmer(
      id: json['id'] ?? '',
      ownerName: json['owner_name'] ?? json['name'] ?? '',
      mobile: json['mobile'] ?? json['phone'] ?? '',
      email: json['email'],
      address: json['address'],
      whatsappMobile: json['whatsapp_mobile'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      animals: (animalsList as List).map((e) => Animal.fromJson(e)).toList().cast<Animal>(),
      image: ((json['image'] ?? json['farmer_photo']) != null && !(json['image'] ?? json['farmer_photo']).toString().startsWith('http'))
          ? '${ApiConfig.imageBaseUrl}${(json['image'] ?? json['farmer_photo']).toString().startsWith('/') ? '' : '/'}${(json['image'] ?? json['farmer_photo'])}'
          : (json['image'] ?? json['farmer_photo']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_name': ownerName,
      'mobile': mobile,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (whatsappMobile != null) 'whatsapp_mobile': whatsappMobile,
      'animals': animals.map((e) => e.toJson()).toList(),
    };
  }

  // For creating new farmer via API
  Map<String, dynamic> toCreateJson() {
    return {
      'owner_name': ownerName,
      'mobile': mobile,
      if (email != null && email!.isNotEmpty) 'email': email,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (whatsappMobile != null && whatsappMobile!.isNotEmpty) 'whatsapp_mobile': whatsappMobile,
      if (image != null && image!.isNotEmpty) 'image': _stripUrl(image),
      'animals': animals.map((e) => e.toCreateJson()).toList(),
    };
  }

  // Convert to Map for UI compatibility (backward compat with existing screens)
  Map<String, dynamic> toDisplayMap() {
    return {
      'id': id,
      'name': ownerName,
      'owner_name': ownerName,
      'phone': mobile,
      'mobile': mobile,
      'email': email ?? '',
      'address': address ?? '',
      'whatsapp_mobile': whatsappMobile,
      'image': image ?? '',
      'animals': animals.map((a) => {
        'id': a.id,
        'name': a.name,
        'breed': a.breed,
        'petId': a.petId,
        'pet_id': a.petId,
        'tag': a.tag,
        'species': a.species,
        'type': a.species,
        'notes': a.notes,
        'animal_id': a.animalId,
        'aiRecords': a.aiRecords.map((r) => r.toJson()).toList(),
        'treatmentRecords': a.treatmentRecords.map((r) => r.toJson()).toList(),
      }).toList(),
    };
  }
}

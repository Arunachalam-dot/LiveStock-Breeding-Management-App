/// Model for AI (Artificial Insemination) schedule records.
class AISchedule {
  final String id;
  final String farmerId;
  final String farmerName;
  final String location;
  final String farmerImage;
  final String animalName;
  final String petId;
  final DateTime dueDate;
  final DateTime? oestrusToDate;
  final String? resultStatus; // 'Success', 'Failure', or null

  AISchedule({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.location,
    required this.farmerImage,
    required this.animalName,
    required this.petId,
    required this.dueDate,
    this.oestrusToDate,
    this.resultStatus,
  });

  factory AISchedule.fromJson(Map<String, dynamic> json) {
    return AISchedule(
      id: json['id']?.toString() ?? '',
      farmerId: json['farmer_id']?.toString() ?? json['farmerId']?.toString() ?? '',
      farmerName: json['farmer_name']?.toString() ?? json['farmerName']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      farmerImage: json['farmer_image']?.toString() ?? json['farmerImage']?.toString() ?? '',
      animalName: json['animal_name']?.toString() ?? json['animalName']?.toString() ?? '',
      petId: json['pet_id']?.toString() ?? json['petId']?.toString() ?? '',
      dueDate: DateTime.tryParse(json['due_date']?.toString() ?? json['dueDate']?.toString() ?? '') ?? DateTime.now(),
      oestrusToDate: json['oestrus_to_date'] != null ? DateTime.tryParse(json['oestrus_to_date'].toString()) : null,
      resultStatus: json['result_status'] ?? json['resultStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmer_id': farmerId,
      'farmer_name': farmerName,
      'location': location,
      'farmer_image': farmerImage,
      'animal_name': animalName,
      'pet_id': petId,
      'due_date': dueDate.toIso8601String(),
      'oestrus_to_date': oestrusToDate?.toIso8601String(),
      'result_status': resultStatus,
    };
  }

  /// Sample data for demonstration
  static List<AISchedule> getSampleData() {
    final now = DateTime.now();
    return [
      AISchedule(
        id: '1',
        farmerId: '#5481625',
        farmerName: 'Kannan',
        location: 'Karur',
        farmerImage: '',
        animalName: 'Sevalai',
        petId: 'P-000114',
        dueDate: now.add(const Duration(days: 10)),
        oestrusToDate: now.add(const Duration(days: 12)),
        resultStatus: null, // Upcoming
      ),
      AISchedule(
        id: '2',
        farmerId: '#5481625',
        farmerName: 'Kannan',
        location: 'Karur',
        farmerImage: '',
        animalName: 'Sevalai',
        petId: 'P-000114',
        dueDate: now.subtract(const Duration(days: 5)),
        oestrusToDate: now.subtract(const Duration(days: 3)),
        resultStatus: null, // Pending
      ),
      AISchedule(
        id: '3',
        farmerId: '#5481626',
        farmerName: 'Ravi',
        location: 'Salem',
        farmerImage: '',
        animalName: 'Lakshmi',
        petId: 'P-000115',
        dueDate: now.subtract(const Duration(days: 20)),
        oestrusToDate: now.subtract(const Duration(days: 18)),
        resultStatus: 'Success', // Success
      ),
      AISchedule(
        id: '4',
        farmerId: '#5481627',
        farmerName: 'Mani',
        location: 'Erode',
        farmerImage: '',
        animalName: 'Gomathi',
        petId: 'P-000116',
        dueDate: now.subtract(const Duration(days: 15)),
        oestrusToDate: now.subtract(const Duration(days: 13)),
        resultStatus: 'Failure', // Failure
      ),
    ];
  }
}

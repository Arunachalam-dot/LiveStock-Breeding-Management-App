import '../core/constants/api_config.dart';

class UserProfile {
  final String id;
  final String displayName;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String? education;
  final String? profileImage;
  final String? address;
  final String? registeredNumber;
  final bool? isActive;
  final String? lastLogin;
  final String? status;
  final String? createdAt;
  final String? updatedAt;
  final String role; // 'admin' or 'doctor'
  
  // New Fields
  final bool? isProfileFilled;
  final bool? isVerified;
  final String? dob;
  final String? gender;
  final String? district;
  final String? state;
  final String? veterinaryDegreeCertificate;
  final String? additionalCertificates;
  final String? specialization;
  final String? addressLine1;
  final String? addressLine2;
  final String? pincode;
  final String? businessName;
  final String? businessGstin;
  final String? employedIn;
  final String? fcmToken;
  final bool hasSeenApprovalNotification; 
  final String? rejectionReason;
  final String? revocationReason;
  final String? approvalStatus;
  final String? nameTitle; // Mr, Miss, Mrs, Dr

  UserProfile({
    required this.id,
    required this.displayName,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    this.education,
    this.profileImage,
    this.address,
    this.registeredNumber,
    this.isActive,
    this.lastLogin,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isProfileFilled,
    this.isVerified,
    this.dob,
    this.gender,
    this.district,
    this.state,
    this.veterinaryDegreeCertificate,
    this.additionalCertificates,
    this.specialization,
    this.addressLine1,
    this.addressLine2,
    this.pincode,
    this.businessName,
    this.businessGstin,
    this.employedIn,
    this.fcmToken,
    this.hasSeenApprovalNotification = false,
    this.rejectionReason,
    this.revocationReason,
    this.approvalStatus,
    this.role = 'doctor',
    this.nameTitle,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      displayName: json['display_name'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      education: json['education'],
      profileImage: (json['profile_image'] != null && !json['profile_image'].toString().startsWith('http'))
          ? '${ApiConfig.imageBaseUrl}/${json['profile_image']}'
          : json['profile_image'],
      address: json['address'],
      registeredNumber: json['registered_number'],
      isActive: json['is_active'],
      lastLogin: json['last_login'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      isProfileFilled: json['is_profile_filled'],
      isVerified: json['is_verified'],
      dob: json['dob'],
      gender: json['gender'],
      district: json['district'],
      state: json['state'],
      veterinaryDegreeCertificate: (json['veterinary_degree_certificate'] != null && !json['veterinary_degree_certificate'].toString().startsWith('http'))
          ? '${ApiConfig.imageBaseUrl}/${json['veterinary_degree_certificate']}'
          : json['veterinary_degree_certificate'],
      additionalCertificates: (json['additional_certificates'] != null && !json['additional_certificates'].toString().startsWith('http'))
          ? '${ApiConfig.imageBaseUrl}/${json['additional_certificates']}'
          : json['additional_certificates'],
      specialization: json['specialization'],
      addressLine1: json['address_line_1'],
      addressLine2: json['address_line_2'],
      pincode: json['pincode'],
      businessName: json['business_name'],
      businessGstin: json['business_gstin'],
      employedIn: json['employed_in'],
      fcmToken: json['fcm_token'],
      hasSeenApprovalNotification: json['has_seen_approval_notification'] ?? false,
      rejectionReason: json['rejection_reason'],
      revocationReason: json['revocation_reason'],
      approvalStatus: json['approval_status'],
      role: json['role'] ?? 'doctor',
      nameTitle: json['name_title'],
    );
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile': mobile,
      'education': education,
      'profile_image': _stripUrl(profileImage),
      'address': address,
      'registered_number': registeredNumber,
      'is_active': isActive,
      'last_login': lastLogin,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'is_profile_filled': isProfileFilled,
      'is_verified': isVerified,
      'dob': dob,
      'gender': gender,
      'district': district,
      'state': state,
      'veterinary_degree_certificate': _stripUrl(veterinaryDegreeCertificate),
      'additional_certificates': _stripUrl(additionalCertificates),
      'specialization': specialization,
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'pincode': pincode,
      'business_name': businessName,
      'business_gstin': businessGstin,
      'employed_in': employedIn,
      'fcm_token': fcmToken,
      'rejection_reason': rejectionReason,
      'revocation_reason': revocationReason,
      'approval_status': approvalStatus,
      'role': role,
      'name_title': nameTitle,
    };
  }

  // Helper for creating profile request (some fields optional/not present on creation)
  Map<String, dynamic> toCreateJson() {
    return {
      'display_name': displayName,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile': mobile,
      'education': education,
      'profile_image': _stripUrl(profileImage),
      'registered_number': registeredNumber,
      'status': status,
      'is_profile_filled': isProfileFilled,
      'is_verified': isVerified,
      'dob': dob,
      'gender': gender,
      'district': district,
      'state': state,
      'address': address,
      'veterinary_degree_certificate': _stripUrl(veterinaryDegreeCertificate),
      'additional_certificates': _stripUrl(additionalCertificates),
      'specialization': specialization,
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'pincode': pincode,
      'business_name': businessName,
      'business_gstin': businessGstin,
      'employed_in': employedIn,
      'fcm_token': fcmToken,
      'rejection_reason': rejectionReason,
      'approval_status': approvalStatus,
      'role': role,
      'name_title': nameTitle,
    };
  }

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? firstName,
    String? lastName,
    String? email,
    String? mobile,
    String? education,
    String? profileImage,
    String? address,
    String? registeredNumber,
    bool? isActive,
    String? lastLogin,
    String? status,
    String? createdAt,
    String? updatedAt,
    bool? isProfileFilled,
    bool? isVerified,
    String? dob,
    String? gender,
    String? district,
    String? state,
    String? veterinaryDegreeCertificate,
    String? additionalCertificates,
    String? specialization,
    String? addressLine1,
    String? addressLine2,
    String? pincode,
    String? businessName,
    String? businessGstin,
    String? employedIn,
    String? fcmToken,
    bool? hasSeenApprovalNotification,
    String? rejectionReason,
    String? revocationReason,
    String? approvalStatus,
    String? role,
    String? nameTitle,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      education: education ?? this.education,
      profileImage: profileImage ?? this.profileImage,
      address: address ?? this.address,
      registeredNumber: registeredNumber ?? this.registeredNumber,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin ?? this.lastLogin,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isProfileFilled: isProfileFilled ?? this.isProfileFilled,
      isVerified: isVerified ?? this.isVerified,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      district: district ?? this.district,
      state: state ?? this.state,
      veterinaryDegreeCertificate: veterinaryDegreeCertificate ?? this.veterinaryDegreeCertificate,
      additionalCertificates: additionalCertificates ?? this.additionalCertificates,
      specialization: specialization ?? this.specialization,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      pincode: pincode ?? this.pincode,
      businessName: businessName ?? this.businessName,
      businessGstin: businessGstin ?? this.businessGstin,
      employedIn: employedIn ?? this.employedIn,
      fcmToken: fcmToken ?? this.fcmToken,
      hasSeenApprovalNotification: hasSeenApprovalNotification ?? this.hasSeenApprovalNotification,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      revocationReason: revocationReason ?? this.revocationReason,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      role: role ?? this.role,
      nameTitle: nameTitle ?? this.nameTitle,
    );
  }

}
class AuthResponse {
  final UserProfile? profile;
  final String? token;
  final bool exists;
  final String role;
  final bool isExistingUser; // New field

  AuthResponse({
    this.profile,
    this.token,
    this.exists = false,
    this.role = 'doctor',
    this.isExistingUser = false,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      profile: json['data'] != null && json['data']['profile'] != null
          ? UserProfile.fromJson(json['data']['profile'])
          : null,
      token: (json['token'] != null) ? json['token'] : (json['data'] != null ? json['data']['token'] : null),
      exists: (json['data'] != null) ? (json['data']['exists'] ?? false) : false,
      role: (json['data'] != null) ? (json['data']['role'] ?? 'doctor') : (json['user'] != null ? (json['user']['role'] ?? 'doctor') : 'doctor'),
      isExistingUser: json['is_existing_user'] ?? false,
    );
  }
}

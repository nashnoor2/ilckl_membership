import 'dart:convert';

class MemberModel {
  final String? id;
  final String? userId;
  final String? membershipNo;
  final String fullName;
  final String? icNumber;
  final String email;
  final String? phoneNumber;
  final String? address;
  final String? okuCategory;
  final String? profilePhoto;
  final String? membershipType;
  final String membershipStatus;
  final DateTime? registrationDate;
  final DateTime? expiryDate;
  final String? title;
  final String? gender;
  final String? nationality;
  final DateTime? dateOfBirth;
  final int? isAdminLevel;

  const MemberModel({
    required this.id,
    required this.userId,
    required this.membershipNo,
    required this.fullName,
    required this.icNumber,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.okuCategory,
    required this.profilePhoto,
    required this.membershipType,
    required this.membershipStatus,
    required this.registrationDate,
    required this.expiryDate,
    required this.title,
    required this.gender,
    required this.nationality,
    required this.dateOfBirth,
    this.isAdminLevel,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str);
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    String? typeName;
    final mt = json['membership_types'];
    if (mt is Map) {
      typeName = mt['name'] as String?;
    } else if (json['membership_type'] is String) {
      typeName = json['membership_type'] as String?;
    }

    return MemberModel(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString(),
      membershipNo: json['membership_no'] as String?,
      fullName: (json['full_name'] as String?) ?? '',
      icNumber: json['ic_number'] as String?,
      email: (json['email'] as String?) ?? '',
      phoneNumber: json['phone_number'] as String?,
      address: json['address'] as String?,
      okuCategory: json['oku_category'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      membershipType: typeName,
      membershipStatus: (json['membership_status'] as String?) ?? 'Pending',
      registrationDate: _parseDate(json['registration_date']),
      title: json['title'] as String?,
      gender: json['gender'] as String?,
      nationality: json['nationality'] as String?,
      dateOfBirth: _parseDate(json['date_of_birth']),
      expiryDate: _parseDate(json['expiry_date']),
      isAdminLevel: _parseInt(json['is_admin']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'membership_no': membershipNo,
      'full_name': fullName,
      'ic_number': icNumber,
      'email': email,
      'phone_number': phoneNumber,
      'address': address,
      'oku_category': okuCategory,
      'profile_photo': profilePhoto,
      'membership_type': membershipType,
      'membership_status': membershipStatus,
      'registration_date': registrationDate?.toIso8601String(),
      'title': title,
      'gender': gender,
      'nationality': nationality,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'expiry_date': expiryDate?.toIso8601String(),
      if (isAdminLevel != null) 'is_admin': isAdminLevel,
    };
  }

  MemberModel copyWith({
    String? id,
    String? userId,
    String? membershipNo,
    String? fullName,
    String? icNumber,
    String? email,
    String? phoneNumber,
    String? address,
    String? okuCategory,
    String? profilePhoto,
    String? membershipType,
    String? membershipStatus,
    DateTime? registrationDate,
    DateTime? expiryDate,
    String? title,
    String? gender,
    String? nationality,
    DateTime? dateOfBirth,
    int? isAdminLevel,
  }) {
    return MemberModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      membershipNo: membershipNo ?? this.membershipNo,
      fullName: fullName ?? this.fullName,
      icNumber: icNumber ?? this.icNumber,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      okuCategory: okuCategory ?? this.okuCategory,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      membershipType: membershipType ?? this.membershipType,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      registrationDate: registrationDate ?? this.registrationDate,
      expiryDate: expiryDate ?? this.expiryDate,
      title: title ?? this.title,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isAdminLevel: isAdminLevel ?? this.isAdminLevel,
    );
  }

  bool get isActive => membershipStatus.toLowerCase() == 'active';

  bool get isAdmin => isAdminLevel != null && isAdminLevel! >= 1 && isAdminLevel! <= 3;

  String get displayNameWithTitle {
    final cleanName = fullName.trim();
    if (title == null || title!.trim().isEmpty) return cleanName;
    return '${title!.trim()} $cleanName';
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'IL';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String get qrData {
    return jsonEncode({
      'membership_no': membershipNo,
      'full_name': fullName,
      'ic_number': icNumber,
      'oku_category': okuCategory,
      'status': membershipStatus,
      'title': title,
      'gender': gender,
      'nationality': nationality,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'expiry_date': expiryDate?.toIso8601String(),
    });
  }
}

import 'package:prop_crm/core/constants/api_constants.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? profileImage;
  final String? gender;
  final String? dateOfBirth;
  final int? age;
  final String role;
  final bool isProfileComplete;
  final List<String> missingFields;
  final String? referralCode;
  final String? referredBy;
  final int? referralBonus;
  final int? totalReferrals;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.profileImage,
    this.gender,
    this.dateOfBirth,
    this.age,
    this.role = 'customer',
    required this.isProfileComplete,
    this.missingFields = const [],
    this.referralCode,
    this.referredBy,
    this.referralBonus,
    this.totalReferrals,
    required this.createdAt,
    required this.updatedAt,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? profileImage,
    String? gender,
    String? dateOfBirth,
    int? age,
    String? role,
    bool? isProfileComplete,
    List<String>? missingFields,
    String? referralCode,
    String? referredBy,
    int? referralBonus,
    int? totalReferrals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      role: role ?? this.role,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      missingFields: missingFields ?? this.missingFields,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      referralBonus: referralBonus ?? this.referralBonus,
      totalReferrals: totalReferrals ?? this.totalReferrals,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Formatted or deterministically derived referral code for customer
  String get effectiveReferralCode {
    if (referralCode != null && referralCode!.trim().isNotEmpty) {
      return referralCode!.trim().toUpperCase();
    }
    final cleanName = name.replaceAll(RegExp(r'[^a-zA-Z]'), '').toUpperCase();
    final prefix = cleanName.isNotEmpty
        ? (cleanName.length >= 4 ? cleanName.substring(0, 4) : cleanName)
        : 'LUXE';
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final suffix = cleanPhone.length >= 4
        ? cleanPhone.substring(cleanPhone.length - 4)
        : '2026';
    return 'LX-$prefix-$suffix';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final explicitComplete =
        json['isProfileComplete'] ?? json['is_profile_complete'];
    final name = json['name'] as String? ?? '';

    final bool isProfileComplete;
    if (explicitComplete is bool) {
      isProfileComplete = explicitComplete;
    } else {
      isProfileComplete = name.trim().length >= 2;
    }

    final rawMissing = json['missingFields'];
    final missingFields = rawMissing is List
        ? rawMissing.map((e) => e.toString()).toList()
        : <String>[];

    final rawAge = json['age'];
    final int? age = rawAge is num
        ? rawAge.toInt()
        : int.tryParse(rawAge?.toString() ?? '');

    final rawProfileImage = json['profilePhoto'] ??
        json['profileImage'] ??
        json['photo'] ??
        json['avatar'] ??
        json['image'] ??
        json['imageUrl'] ??
        json['profilePic'] ??
        json['profile_photo'] ??
        json['profile_image'];
    final parsedProfileImage = ApiConstants.resolveImageUrl(rawProfileImage);

    return UserModel(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      name: name,
      phone: (json['phone'] ?? json['mobileNumber'] ?? '') as String? ?? '',
      email: json['email'] as String? ?? '',
      profileImage: parsedProfileImage,
      gender: json['gender'] as String?,
      dateOfBirth: (json['dob'] ?? json['dateOfBirth']) as String?,
      age: age,
      role: (json['role'] ?? 'customer').toString(),
      isProfileComplete: isProfileComplete,
      missingFields: missingFields,
      referralCode: (json['referralCode'] ?? json['referral_code']) as String?,
      referredBy: (json['referredBy'] ?? json['referred_by']) as String?,
      referralBonus: (json['referralBonus'] ??
              json['referral_bonus'] ??
              json['bonusPoints']) is num
          ? (json['referralBonus'] ??
                  json['referral_bonus'] ??
                  json['bonusPoints'])
              .toInt()
          : int.tryParse(
              (json['referralBonus'] ??
                      json['referral_bonus'] ??
                      json['bonusPoints'])
                  ?.toString() ??
                  '',
            ),
      totalReferrals: (json['totalReferrals'] ?? json['total_referrals']) is num
          ? (json['totalReferrals'] ?? json['total_referrals']).toInt()
          : int.tryParse(
              (json['totalReferrals'] ?? json['total_referrals'])?.toString() ??
                  '',
            ),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'mobileNumber': phone,
      'email': email,
      'profilePhoto': profileImage,
      'profileImage': profileImage,
      'gender': gender,
      'dateOfBirth': dateOfBirth,
      'dob': dateOfBirth,
      'age': age,
      'role': role,
      'isProfileComplete': isProfileComplete,
      'missingFields': missingFields,
      if (referralCode != null) 'referralCode': referralCode,
      if (referredBy != null) 'referredBy': referredBy,
      if (referralBonus != null) 'referralBonus': referralBonus,
      if (totalReferrals != null) 'totalReferrals': totalReferrals,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.phone == phone &&
        other.email == email &&
        other.profileImage == profileImage &&
        other.gender == gender &&
        other.dateOfBirth == dateOfBirth &&
        other.isProfileComplete == isProfileComplete;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    email,
    profileImage,
    gender,
    dateOfBirth,
    isProfileComplete,
  );
}

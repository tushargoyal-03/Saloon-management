class ReferralInfoModel {
  final String referralCode;
  final String? referralLink;
  final int bonusPerReferral;
  final double refereeDiscount;
  final int totalReferrals;
  final int totalBonusEarned;
  final String? referredBy;
  final bool hasRedeemedReferral;
  final List<String> terms;

  const ReferralInfoModel({
    required this.referralCode,
    this.referralLink,
    this.bonusPerReferral = 150,
    this.refereeDiscount = 100.0,
    this.totalReferrals = 0,
    this.totalBonusEarned = 0,
    this.referredBy,
    this.hasRedeemedReferral = false,
    this.terms = const [
      'Share your referral code with friends and family.',
      'They receive flat ₹100 OFF on their first salon booking.',
      'You receive 150 Loyalty Bonus Points once their service is completed.',
      'Bonus points are directly credited to your Loyalty Wallet.',
    ],
  });

  factory ReferralInfoModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;

    final termsRaw = data['terms'] ?? data['termsAndConditions'];
    final termsList = termsRaw is List
        ? termsRaw.map((e) => e.toString()).toList()
        : const [
            'Share your referral code with friends and family.',
            'They receive flat ₹100 OFF on their first salon booking.',
            'You receive 150 Loyalty Bonus Points once their service is completed.',
            'Bonus points are directly credited to your Loyalty Wallet.',
          ];

    return ReferralInfoModel(
      referralCode: (data['referralCode'] ?? data['code'] ?? '').toString(),
      referralLink: data['referralLink']?.toString(),
      bonusPerReferral: (data['bonusPerReferral'] as num?)?.toInt() ?? 150,
      refereeDiscount: (data['refereeDiscount'] as num?)?.toDouble() ?? 100.0,
      totalReferrals: (data['totalReferrals'] as num?)?.toInt() ?? 0,
      totalBonusEarned: (data['totalBonusEarned'] as num?)?.toInt() ?? 0,
      referredBy: data['referredBy']?.toString(),
      hasRedeemedReferral: data['hasRedeemedReferral'] as bool? ??
          (data['referredBy'] != null && data['referredBy'].toString().isNotEmpty),
      terms: termsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'referralCode': referralCode,
      'referralLink': referralLink,
      'bonusPerReferral': bonusPerReferral,
      'refereeDiscount': refereeDiscount,
      'totalReferrals': totalReferrals,
      'totalBonusEarned': totalBonusEarned,
      'referredBy': referredBy,
      'hasRedeemedReferral': hasRedeemedReferral,
      'terms': terms,
    };
  }

  ReferralInfoModel copyWith({
    String? referralCode,
    String? referralLink,
    int? bonusPerReferral,
    double? refereeDiscount,
    int? totalReferrals,
    int? totalBonusEarned,
    String? referredBy,
    bool? hasRedeemedReferral,
    List<String>? terms,
  }) {
    return ReferralInfoModel(
      referralCode: referralCode ?? this.referralCode,
      referralLink: referralLink ?? this.referralLink,
      bonusPerReferral: bonusPerReferral ?? this.bonusPerReferral,
      refereeDiscount: refereeDiscount ?? this.refereeDiscount,
      totalReferrals: totalReferrals ?? this.totalReferrals,
      totalBonusEarned: totalBonusEarned ?? this.totalBonusEarned,
      referredBy: referredBy ?? this.referredBy,
      hasRedeemedReferral: hasRedeemedReferral ?? this.hasRedeemedReferral,
      terms: terms ?? this.terms,
    );
  }
}

class ApplyReferralResult {
  final bool success;
  final String message;
  final int bonusPoints;
  final double discountAmount;

  const ApplyReferralResult({
    required this.success,
    required this.message,
    this.bonusPoints = 0,
    this.discountAmount = 0.0,
  });

  factory ApplyReferralResult.fromJson(Map<String, dynamic> json) {
    return ApplyReferralResult(
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString() ?? 'Referral code applied successfully!',
      bonusPoints: (json['bonusPoints'] as num?)?.toInt() ?? 100,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 100.0,
    );
  }
}

class ReferralHistoryItem {
  final String id;
  final String refereeName;
  final String status;
  final int bonusEarned;
  final DateTime date;

  const ReferralHistoryItem({
    required this.id,
    required this.refereeName,
    required this.status,
    required this.bonusEarned,
    required this.date,
  });

  factory ReferralHistoryItem.fromJson(Map<String, dynamic> json) {
    return ReferralHistoryItem(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      refereeName: json['refereeName']?.toString() ?? 'Friend',
      status: json['status']?.toString() ?? 'completed',
      bonusEarned: (json['bonusEarned'] as num?)?.toInt() ?? 150,
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

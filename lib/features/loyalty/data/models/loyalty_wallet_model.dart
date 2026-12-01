class LoyaltyWalletModel {
  final int loyaltyPoints;
  final double rupeeValue;
  final int lifetimeEarnedPoints;
  final String tier;
  final double cashbackRate;
  final double maxRedemptionPercentage;

  const LoyaltyWalletModel({
    required this.loyaltyPoints,
    required this.rupeeValue,
    required this.lifetimeEarnedPoints,
    required this.tier,
    required this.cashbackRate,
    required this.maxRedemptionPercentage,
  });

  factory LoyaltyWalletModel.fromJson(Map<String, dynamic> json) {
    var data = json;
    for (final key in ['data', 'wallet', 'loyalty', 'loyaltyWallet']) {
      if (data[key] is Map) {
        data = Map<String, dynamic>.from(data[key] as Map);
      }
    }

    final points =
        _parseInt(
          _firstNonNull(data, [
            'loyaltyPoints',
            'points',
            'balance',
            'availablePoints',
            'currentBalance',
            'walletBalance',
            'totalPoints',
            'loyalty_points',
            'available_points',
          ]),
        ) ??
        0;

    final rupeeVal =
        _parseDouble(
          _firstNonNull(data, [
            'rupeeValue',
            'rupee_value',
            'cashValue',
            'cash_value',
            'valueInRupees',
            'monetaryValue',
            'amount',
          ]),
        ) ??
        points.toDouble();

    final lifetime =
        _parseInt(
          _firstNonNull(data, [
            'lifetimeEarnedPoints',
            'lifetimePoints',
            'totalEarnedPoints',
            'totalEarned',
            'lifetimeEarned',
            'earnedPoints',
            'lifetime_earned_points',
            'total_earned_points',
          ]),
        ) ??
        0;

    final tierValue =
        _firstNonNull(data, [
          'tier',
          'tierName',
          'loyaltyTier',
          'level',
          'tier_name',
        ])?.toString() ??
        'Standard';

    final cashback =
        _parseDouble(
          _firstNonNull(data, [
            'cashbackRate',
            'cashbackPercentage',
            'cashbackPercent',
            'earnRate',
            'cashback_rate',
            'cashback_percentage',
          ]),
        ) ??
        5.0;

    final maxRedemption =
        _parseDouble(
          _firstNonNull(data, [
            'maxRedemptionPercentage',
            'maxRedemptionPercent',
            'maxRedeemPercentage',
            'maxRedemption',
            'redemptionLimitPercentage',
            'max_redemption_percentage',
          ]),
        ) ??
        10.0;

    return LoyaltyWalletModel(
      loyaltyPoints: points,
      rupeeValue: rupeeVal,
      lifetimeEarnedPoints: lifetime,
      tier: tierValue.isNotEmpty ? tierValue : 'Standard',
      cashbackRate: cashback,
      maxRedemptionPercentage: maxRedemption,
    );
  }

  static dynamic _firstNonNull(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map[key] != null) return map[key];
    }
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    return num.tryParse(value.toString())?.toInt();
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return num.tryParse(value.toString())?.toDouble();
  }

  Map<String, dynamic> toJson() {
    return {
      'loyaltyPoints': loyaltyPoints,
      'rupeeValue': rupeeValue,
      'lifetimeEarnedPoints': lifetimeEarnedPoints,
      'tier': tier,
      'cashbackRate': cashbackRate,
      'maxRedemptionPercentage': maxRedemptionPercentage,
    };
  }
}

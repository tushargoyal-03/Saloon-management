class LoyaltyTransactionModel {
  final String id;
  final String type; // 'EARN' | 'REDEEM' | 'REFUND'
  final int points;
  final int balanceAfter;
  final String description;
  final DateTime createdAt;

  const LoyaltyTransactionModel({
    required this.id,
    required this.type,
    required this.points,
    required this.balanceAfter,
    required this.description,
    required this.createdAt,
  });

  bool get isEarn {
    final t = type.toUpperCase();
    return t == 'EARN' ||
        t == 'EARNED' ||
        t == 'CREDIT' ||
        t == 'CREDITED' ||
        t == 'CASHBACK' ||
        t == 'BONUS' ||
        t == 'REFERRAL' ||
        t == 'ADD';
  }

  bool get isRedeem {
    final t = type.toUpperCase();
    return t == 'REDEEM' ||
        t == 'REDEEMED' ||
        t == 'DEBIT' ||
        t == 'DEBITED' ||
        t == 'DEDUCT' ||
        t == 'SPEND' ||
        t == 'USED';
  }

  bool get isRefund {
    final t = type.toUpperCase();
    return t == 'REFUND' || t == 'REFUNDED' || t == 'REVERSAL' || t == 'REVERT';
  }

  factory LoyaltyTransactionModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyTransactionModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      type: (json['type'] ?? 'EARN').toString(),
      points: (json['points'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balanceAfter'] as num?)?.toInt() ?? 0,
      description: (json['description'] ?? '').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'points': points,
      'balanceAfter': balanceAfter,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

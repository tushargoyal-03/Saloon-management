class PricingBreakdown {
  final double packagePrice;
  final double productAddonPrice;
  final double discount;
  final double taxRate;
  final double taxAmount;
  final double totalAmount;

  const PricingBreakdown({
    required this.packagePrice,
    this.productAddonPrice = 0.0,
    required this.discount,
    required this.taxRate,
    required this.taxAmount,
    required this.totalAmount,
  });

  /// Check if a discount is applied
  bool get hasDiscount => discount > 0.0;

  /// Default tax rate (Zero GST per API contract)
  static const double defaultTaxRate = 0.0;

  /// Calculates pricing with exact integer rupee precision to eliminate floating-point inaccuracies
  factory PricingBreakdown.calculate({
    required double packagePrice,
    double productAddonPrice = 0.0,
    double discount = 0.0,
    double taxRate = defaultTaxRate,
  }) {
    final cleanPackagePrice = (packagePrice * 100).round() / 100.0;
    final cleanProductPrice = (productAddonPrice * 100).round() / 100.0;
    final cleanDiscount = (discount * 100).round() / 100.0;

    final subtotal = cleanPackagePrice + cleanProductPrice;
    final taxableAmount = (subtotal - cleanDiscount > 0) ? (subtotal - cleanDiscount) : 0.0;
    final roundedTax = (taxableAmount * taxRate).roundToDouble();
    final calculatedTotal = subtotal - cleanDiscount + roundedTax;
    final cleanTotal = calculatedTotal > 0 ? calculatedTotal.roundToDouble() : 0.0;

    return PricingBreakdown(
      packagePrice: cleanPackagePrice.roundToDouble(),
      productAddonPrice: cleanProductPrice.roundToDouble(),
      discount: cleanDiscount.roundToDouble(),
      taxRate: taxRate,
      taxAmount: roundedTax,
      totalAmount: cleanTotal,
    );
  }

  PricingBreakdown copyWith({
    double? packagePrice,
    double? productAddonPrice,
    double? discount,
    double? taxRate,
    double? taxAmount,
    double? totalAmount,
  }) {
    return PricingBreakdown(
      packagePrice: packagePrice ?? this.packagePrice,
      productAddonPrice: productAddonPrice ?? this.productAddonPrice,
      discount: discount ?? this.discount,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  factory PricingBreakdown.fromJson(Map<String, dynamic> json) {
    return PricingBreakdown(
      packagePrice: (json['packagePrice'] as num?)?.toDouble() ?? 0.0,
      productAddonPrice: (json['productAddonPrice'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? defaultTaxRate,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'packagePrice': packagePrice,
      if (productAddonPrice > 0) 'productAddonPrice': productAddonPrice,
      'discount': discount,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'totalAmount': totalAmount,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PricingBreakdown &&
          runtimeType == other.runtimeType &&
          packagePrice == other.packagePrice &&
          productAddonPrice == other.productAddonPrice &&
          discount == other.discount &&
          taxRate == other.taxRate &&
          taxAmount == other.taxAmount &&
          totalAmount == other.totalAmount;

  @override
  int get hashCode =>
      packagePrice.hashCode ^
      productAddonPrice.hashCode ^
      discount.hashCode ^
      taxRate.hashCode ^
      taxAmount.hashCode ^
      totalAmount.hashCode;
}

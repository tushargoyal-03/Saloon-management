import 'package:prop_crm/features/booking_summary/data/models/booking_summary_model.dart';
import 'package:prop_crm/features/payment/data/models/payment_method_model.dart';

class CreateBookingRequestModel {
  final String branchId;
  final String date;
  final String timeSlot;
  final String? chairNumber;
  final String paymentMethod;
  final String serviceId;
  final String? productId;
  final String stylistId;
  final String? couponCode;
  final int? pointsRedeemed;
  final String? notes;
  final String? transactionId;
  final String? paymentId;
  final String? allergies;
  final String? serviceDescription;
  final String? previousProductUsage;

  const CreateBookingRequestModel({
    required this.branchId,
    required this.date,
    required this.timeSlot,
    this.chairNumber,
    required this.paymentMethod,
    required this.serviceId,
    this.productId,
    this.stylistId = 'any',
    this.couponCode,
    this.pointsRedeemed,
    this.notes,
    this.transactionId,
    this.paymentId,
    this.allergies,
    this.serviceDescription,
    this.previousProductUsage,
  });

  static String normalizePaymentMethod(dynamic method) {
    if (method is PaymentMethodModel) {
      if (method.code != null && method.code!.trim().isNotEmpty) {
        final c = method.code!.toLowerCase().trim();
        if (c == 'cash' || c == 'cod' || c == 'offline') return 'cash';
        if (c == 'jigropay' || c == 'online' || c == 'upi') return c;
      }
      if (method.type == PaymentMethodType.cod) return 'cash';
      if (method.type == PaymentMethodType.card) return 'card';
      if (method.type == PaymentMethodType.upi) return 'upi';
      return normalizePaymentMethod(method.title);
    }
    final str = method?.toString() ?? '';
    final lower = str.trim().toLowerCase();
    if (lower.contains('cash') ||
        lower.contains('salon') ||
        lower.contains('cod') ||
        lower.contains('reception') ||
        lower.contains('desk') ||
        lower.contains('offline')) {
      return 'cash';
    }
    if (lower.contains('card')) return 'card';
    if (lower.contains('jigropay')) return 'jigropay';
    if (lower.contains('upi')) return 'upi';
    if (lower.contains('online') || lower.contains('gateway')) return 'online';
    return 'online';
  }

  factory CreateBookingRequestModel.fromSummaryAndPayment({
    required BookingSummaryModel summary,
    required PaymentMethodModel paymentMethod,
    required String branchId,
    String? chairNumber,
    String? productId,
    String stylistId = 'any',
    String? couponCode,
    int? pointsRedeemed,
    String? notes,
    String? transactionId,
    String? paymentId,
    String? allergies,
    String? serviceDescription,
    String? previousProductUsage,
  }) {
    final dateStr = summary.scheduledDate.date
        .toIso8601String()
        .split('T')
        .first;

    final resolvedAllergies = allergies ?? summary.allergies;
    final resolvedServiceDescription =
        serviceDescription ?? summary.serviceDescription;
    final resolvedProductUsage =
        previousProductUsage ?? summary.previousProductUsage;

    final noteParts = <String>[];
    final baseNotes = notes ?? summary.specialInstructions;
    if (baseNotes != null && baseNotes.trim().isNotEmpty) {
      noteParts.add(baseNotes.trim());
    }
    if (resolvedAllergies != null && resolvedAllergies.trim().isNotEmpty) {
      noteParts.add('Allergies/Skin Issues: ${resolvedAllergies.trim()}');
    }
    if (resolvedServiceDescription != null &&
        resolvedServiceDescription.trim().isNotEmpty) {
      noteParts.add('Service Description: ${resolvedServiceDescription.trim()}');
    }
    if (resolvedProductUsage != null &&
        resolvedProductUsage.trim().isNotEmpty) {
      noteParts.add('Previous Product Usage: ${resolvedProductUsage.trim()}');
    }

    final combinedNotes = noteParts.isNotEmpty ? noteParts.join('\n') : null;

    return CreateBookingRequestModel(
      branchId: branchId,
      date: dateStr,
      timeSlot: summary.timeSlot.bookingTimeSlot,
      chairNumber: chairNumber ?? summary.chairNumber,
      paymentMethod: normalizePaymentMethod(paymentMethod),
      serviceId: summary.service.id,
      productId: (productId != null && productId.trim().isNotEmpty)
          ? productId
          : (summary.selectedProduct?.id ?? summary.productId),
      stylistId: stylistId != 'any' ? stylistId : (summary.stylistId ?? 'any'),
      couponCode: couponCode ?? summary.appliedCoupon?.code,
      pointsRedeemed: pointsRedeemed,
      notes: combinedNotes,
      transactionId: transactionId,
      paymentId: paymentId,
      allergies: resolvedAllergies,
      serviceDescription: resolvedServiceDescription,
      previousProductUsage: resolvedProductUsage,
    );
  }

  CreateBookingRequestModel copyWith({
    String? branchId,
    String? date,
    String? timeSlot,
    String? chairNumber,
    String? paymentMethod,
    String? serviceId,
    String? productId,
    bool clearProductId = false,
    String? stylistId,
    String? couponCode,
    int? pointsRedeemed,
    String? notes,
    String? transactionId,
    String? paymentId,
    String? allergies,
    bool clearAllergies = false,
    String? serviceDescription,
    bool clearServiceDescription = false,
    String? previousProductUsage,
    bool clearPreviousProductUsage = false,
  }) {
    return CreateBookingRequestModel(
      branchId: branchId ?? this.branchId,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      chairNumber: chairNumber ?? this.chairNumber,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      serviceId: serviceId ?? this.serviceId,
      productId: clearProductId ? null : productId ?? this.productId,
      stylistId: stylistId ?? this.stylistId,
      couponCode: couponCode ?? this.couponCode,
      pointsRedeemed: pointsRedeemed ?? this.pointsRedeemed,
      notes: notes ?? this.notes,
      transactionId: transactionId ?? this.transactionId,
      paymentId: paymentId ?? this.paymentId,
      allergies: clearAllergies ? null : (allergies ?? this.allergies),
      serviceDescription: clearServiceDescription
          ? null
          : (serviceDescription ?? this.serviceDescription),
      previousProductUsage: clearPreviousProductUsage
          ? null
          : (previousProductUsage ?? this.previousProductUsage),
    );
  }

  factory CreateBookingRequestModel.fromJson(Map<String, dynamic> json) {
    final cartList =
        json['cartItems'] as List? ?? json['items'] as List? ?? [];
    final item = cartList.isNotEmpty && cartList.first is Map
        ? Map<String, dynamic>.from(cartList.first as Map)
        : <String, dynamic>{};

    final rawProductId = item['productId'] as String?;

    return CreateBookingRequestModel(
      branchId: json['branchId'] as String? ?? '',
      date: json['date'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      chairNumber: json['chairNumber'] as String?,
      paymentMethod: json['paymentMethod'] as String? ?? 'online',
      serviceId: item['serviceId'] as String? ?? '',
      productId: rawProductId?.trim().isNotEmpty == true ? rawProductId : null,
      stylistId: (item['stylist'] ?? item['stylistId']) as String? ?? 'any',
      couponCode: json['couponCode'] as String?,
      pointsRedeemed: (json['pointsRedeemed'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      transactionId: (json['transactionId'] ?? json['txnId']) as String?,
      paymentId: json['paymentId'] as String?,
      allergies: json['allergies'] as String?,
      serviceDescription: json['serviceDescription'] as String?,
      previousProductUsage: json['previousProductUsage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final cartItem = <String, dynamic>{'serviceId': serviceId};
    if (stylistId.isNotEmpty && stylistId != 'any') {
      cartItem['stylist'] = stylistId;
    }
    if (productId != null && productId!.trim().isNotEmpty) {
      cartItem['productId'] = productId!.trim();
    }

    final legacyItem = <String, dynamic>{
      'serviceId': serviceId,
      'stylistId': stylistId,
    };
    if (productId != null && productId!.trim().isNotEmpty) {
      legacyItem['productId'] = productId!.trim();
    }

    return {
      'branchId': branchId,
      'branch': branchId,
      'serviceId': serviceId,
      'service': serviceId,
      'date': date,
      'timeSlot': timeSlot,
      if (chairNumber != null && chairNumber!.trim().isNotEmpty)
        'chairNumber': chairNumber!.trim(),
      // Primary contract spec: cartItems: [{ serviceId, stylist }]
      'cartItems': [cartItem],
      // Backward-compatible legacy items
      'items': [legacyItem],
      'paymentMethod': normalizePaymentMethod(paymentMethod),
      if (couponCode != null && couponCode!.trim().isNotEmpty)
        'couponCode': couponCode,
      if (pointsRedeemed != null && pointsRedeemed! > 0)
        'pointsRedeemed': pointsRedeemed,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes,
      if (allergies != null && allergies!.trim().isNotEmpty)
        'allergies': allergies!.trim(),
      if (serviceDescription != null && serviceDescription!.trim().isNotEmpty)
        'serviceDescription': serviceDescription!.trim(),
      if (previousProductUsage != null &&
          previousProductUsage!.trim().isNotEmpty)
        'previousProductUsage': previousProductUsage!.trim(),
      if (transactionId != null && transactionId!.trim().isNotEmpty) ...{
        'transactionId': transactionId!.trim(),
        'txnId': transactionId!.trim(),
      },
      if (paymentId != null && paymentId!.trim().isNotEmpty)
        'paymentId': paymentId!.trim(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateBookingRequestModel &&
          branchId == other.branchId &&
          date == other.date &&
          timeSlot == other.timeSlot &&
          paymentMethod == other.paymentMethod &&
          serviceId == other.serviceId &&
          productId == other.productId &&
          stylistId == other.stylistId &&
          couponCode == other.couponCode &&
          pointsRedeemed == other.pointsRedeemed &&
          notes == other.notes &&
          transactionId == other.transactionId &&
          paymentId == other.paymentId &&
          allergies == other.allergies &&
          serviceDescription == other.serviceDescription &&
          previousProductUsage == other.previousProductUsage;

  @override
  int get hashCode => Object.hash(
    branchId,
    date,
    timeSlot,
    paymentMethod,
    serviceId,
    productId,
    stylistId,
    couponCode,
    pointsRedeemed,
    notes,
    transactionId,
    paymentId,
    allergies,
    serviceDescription,
    previousProductUsage,
  );
}

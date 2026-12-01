import 'package:prop_crm/features/addresses/data/models/address_model.dart';
import 'package:prop_crm/features/branches/data/models/branch_model.dart';
import 'package:prop_crm/features/date_time/data/models/service_date_model.dart';
import 'package:prop_crm/features/date_time/data/models/time_slot_model.dart';
import 'package:prop_crm/features/offers/data/models/coupon_model.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';

import 'pricing_breakdown_model.dart';

class BookingSummaryModel {
  final ServiceModel service;
  final ServicePackageModel? package;
  final AddressModel address;
  final BranchModel? branch;
  final ServiceDateModel scheduledDate;
  final TimeSlotModel timeSlot;
  final PricingBreakdown pricing;
  final CouponModel? appliedCoupon;
  final String? specialInstructions;
  final String? stylistId;
  final String? stylistName;
  final String? chairNumber;
  final String? productId;
  final ConsumableProduct? selectedProduct;
  final String? allergies;
  final String? serviceDescription;
  final String? previousProductUsage;

  const BookingSummaryModel({
    required this.service,
    this.package,
    required this.address,
    this.branch,
    required this.scheduledDate,
    required this.timeSlot,
    required this.pricing,
    this.appliedCoupon,
    this.specialInstructions,
    this.stylistId,
    this.stylistName,
    this.chairNumber,
    this.productId,
    this.selectedProduct,
    this.allergies,
    this.serviceDescription,
    this.previousProductUsage,
  });

  // Package and address are optional.
  // Service, branch, date, time slot and valid pricing are required.
  bool get isValid =>
      service.id.trim().isNotEmpty &&
      branch != null &&
      branch!.id.trim().isNotEmpty &&
      timeSlot.id.trim().isNotEmpty &&
      scheduledDate.isAvailable &&
      timeSlot.isAvailable &&
      pricing.totalAmount > 0;

  // Formatted appointment schedule
  String get formattedSchedule =>
      '${scheduledDate.dayName}, ${scheduledDate.dayNumber} '
      '${scheduledDate.monthName} • ${timeSlot.formattedLabel}';

  BookingSummaryModel copyWith({
    ServiceModel? service,
    ServicePackageModel? package,
    bool clearPackage = false,
    AddressModel? address,
    BranchModel? branch,
    bool clearBranch = false,
    ServiceDateModel? scheduledDate,
    TimeSlotModel? timeSlot,
    PricingBreakdown? pricing,
    CouponModel? appliedCoupon,
    bool clearAppliedCoupon = false,
    String? specialInstructions,
    bool clearSpecialInstructions = false,
    String? stylistId,
    bool clearStylistId = false,
    String? stylistName,
    bool clearStylistName = false,
    String? chairNumber,
    bool clearChairNumber = false,
    String? productId,
    bool clearProductId = false,
    ConsumableProduct? selectedProduct,
    bool clearSelectedProduct = false,
    String? allergies,
    bool clearAllergies = false,
    String? serviceDescription,
    bool clearServiceDescription = false,
    String? previousProductUsage,
    bool clearPreviousProductUsage = false,
  }) {
    return BookingSummaryModel(
      service: service ?? this.service,
      package: clearPackage ? null : (package ?? this.package),
      address: address ?? this.address,
      branch: clearBranch ? null : (branch ?? this.branch),
      scheduledDate: scheduledDate ?? this.scheduledDate,
      timeSlot: timeSlot ?? this.timeSlot,
      pricing: pricing ?? this.pricing,
      appliedCoupon: clearAppliedCoupon
          ? null
          : (appliedCoupon ?? this.appliedCoupon),
      specialInstructions: clearSpecialInstructions
          ? null
          : (specialInstructions ?? this.specialInstructions),
      stylistId: clearStylistId ? null : (stylistId ?? this.stylistId),
      stylistName: clearStylistName ? null : (stylistName ?? this.stylistName),
      chairNumber: clearChairNumber ? null : (chairNumber ?? this.chairNumber),
      productId: clearProductId ? null : (productId ?? this.productId),
      selectedProduct: clearSelectedProduct ? null : (selectedProduct ?? this.selectedProduct),
      allergies: clearAllergies ? null : (allergies ?? this.allergies),
      serviceDescription: clearServiceDescription
          ? null
          : (serviceDescription ?? this.serviceDescription),
      previousProductUsage: clearPreviousProductUsage
          ? null
          : (previousProductUsage ?? this.previousProductUsage),
    );
  }

  factory BookingSummaryModel.fromJson(Map<String, dynamic> json) {
    return BookingSummaryModel(
      service: ServiceModel.fromJson(json['service'] as Map<String, dynamic>),

      package: json['package'] != null
          ? ServicePackageModel.fromJson(
              json['package'] as Map<String, dynamic>,
            )
          : null,

      address: json['address'] != null
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : const AddressModel(
              id: 'branch_loc',
              userId: 'salon',
              label: 'Salon Branch',
              houseNumber: '',
              addressLine: 'Salon Branch Location',
              city: '',
              state: '',
              pincode: '',
            ),

      branch: json['branch'] != null
          ? BranchModel.fromJson(json['branch'] as Map<String, dynamic>)
          : null,

      scheduledDate: ServiceDateModel.fromJson(
        json['scheduledDate'] as Map<String, dynamic>,
      ),

      timeSlot: TimeSlotModel.fromJson(
        json['timeSlot'] as Map<String, dynamic>,
      ),

      pricing: PricingBreakdown.fromJson(
        json['pricing'] as Map<String, dynamic>,
      ),

      appliedCoupon: json['appliedCoupon'] != null
          ? CouponModel.fromJson(json['appliedCoupon'] as Map<String, dynamic>)
          : null,

      specialInstructions: json['specialInstructions'] as String?,
      stylistId: json['stylistId'] as String?,
      stylistName: json['stylistName'] as String?,
      chairNumber: json['chairNumber'] as String?,
      productId: json['productId'] as String?,
      selectedProduct: json['selectedProduct'] is Map<String, dynamic>
          ? ConsumableProduct.fromJson(json['selectedProduct'] as Map<String, dynamic>)
          : null,
      allergies: json['allergies'] as String?,
      serviceDescription: json['serviceDescription'] as String?,
      previousProductUsage: json['previousProductUsage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service': service.toJson(),

      if (package != null) 'package': package!.toJson(),

      'address': address.toJson(),

      if (branch != null) 'branch': branch!.toJson(),

      'scheduledDate': scheduledDate.toJson(),
      'timeSlot': timeSlot.toJson(),
      'pricing': pricing.toJson(),

      if (appliedCoupon != null) 'appliedCoupon': appliedCoupon!.toJson(),

      if (specialInstructions != null)
        'specialInstructions': specialInstructions,
      if (stylistId != null) 'stylistId': stylistId,
      if (stylistName != null) 'stylistName': stylistName,
      if (chairNumber != null) 'chairNumber': chairNumber,
      if (productId != null) 'productId': productId,
      if (selectedProduct != null)
        'selectedProduct': {
          '_id': selectedProduct!.id,
          'name': selectedProduct!.name,
          'brand': selectedProduct!.brand,
          'category': selectedProduct!.description,
          'servicePriceModifier': selectedProduct!.addedPrice,
          'durationModifier': selectedProduct!.addedDuration,
          'price': selectedProduct!.price,
        },
      if (allergies != null) 'allergies': allergies,
      if (serviceDescription != null)
        'serviceDescription': serviceDescription,
      if (previousProductUsage != null)
        'previousProductUsage': previousProductUsage,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingSummaryModel &&
          runtimeType == other.runtimeType &&
          service == other.service &&
          package == other.package &&
          branch == other.branch &&
          address == other.address &&
          scheduledDate == other.scheduledDate &&
          timeSlot == other.timeSlot &&
          pricing == other.pricing &&
          appliedCoupon == other.appliedCoupon &&
          specialInstructions == other.specialInstructions &&
          stylistId == other.stylistId &&
          stylistName == other.stylistName &&
          chairNumber == other.chairNumber &&
          productId == other.productId &&
          selectedProduct?.id == other.selectedProduct?.id &&
          allergies == other.allergies &&
          serviceDescription == other.serviceDescription &&
          previousProductUsage == other.previousProductUsage;

  @override
  int get hashCode => Object.hash(
    service,
    package,
    branch,
    address,
    scheduledDate,
    timeSlot,
    pricing,
    appliedCoupon,
    specialInstructions,
    stylistId,
    stylistName,
    chairNumber,
    productId,
    selectedProduct?.id,
    allergies,
    serviceDescription,
    previousProductUsage,
  );
}

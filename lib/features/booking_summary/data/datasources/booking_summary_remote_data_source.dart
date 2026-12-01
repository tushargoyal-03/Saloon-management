import 'package:prop_crm/core/networking/api_client.dart';
import 'package:prop_crm/features/addresses/data/models/address_model.dart';
import 'package:prop_crm/features/date_time/data/models/service_date_model.dart';
import 'package:prop_crm/features/date_time/data/models/time_slot_model.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';

import '../models/booking_summary_model.dart';
import '../models/pricing_breakdown_model.dart';

abstract class BookingSummaryRemoteDataSource {
  Future<BookingSummaryModel> calculateSummary({
    required ServiceModel service,
    required ServicePackageModel? package,
    required AddressModel address,
    required ServiceDateModel date,
    required TimeSlotModel timeSlot,
    ConsumableProduct? selectedProduct,
    double discount = 0.0,
    double taxRate = PricingBreakdown.defaultTaxRate,
  });
}

class BookingSummaryRemoteDataSourceImpl
    implements BookingSummaryRemoteDataSource {
  final ApiClient apiService;

  BookingSummaryRemoteDataSourceImpl({required this.apiService});

  @override
  Future<BookingSummaryModel> calculateSummary({
    required ServiceModel service,
    required ServicePackageModel? package,
    required AddressModel address,
    required ServiceDateModel date,
    required TimeSlotModel timeSlot,
    ConsumableProduct? selectedProduct,
    double discount = 0.0,
    double taxRate = PricingBreakdown.defaultTaxRate,
  }) async {
    final bookingPrice = package?.price ?? service.startingPrice;

    final pricing = PricingBreakdown.calculate(
      packagePrice: bookingPrice,
      productAddonPrice: selectedProduct?.addedPrice ?? 0.0,
      discount: discount,
      taxRate: taxRate,
    );

    return BookingSummaryModel(
      service: service,
      package: package,
      address: address,
      scheduledDate: date,
      timeSlot: timeSlot,
      pricing: pricing,
      productId: selectedProduct?.id,
      selectedProduct: selectedProduct,
    );
  }
}

class MockBookingSummaryRemoteDataSource
    implements BookingSummaryRemoteDataSource {
  @override
  Future<BookingSummaryModel> calculateSummary({
    required ServiceModel service,
    required ServicePackageModel? package,
    required AddressModel address,
    required ServiceDateModel date,
    required TimeSlotModel timeSlot,
    ConsumableProduct? selectedProduct,
    double discount = 0.0,
    double taxRate = PricingBreakdown.defaultTaxRate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));

    final bookingPrice = package?.price ?? service.startingPrice;

    final pricing = PricingBreakdown.calculate(
      packagePrice: bookingPrice,
      productAddonPrice: selectedProduct?.addedPrice ?? 0.0,
      discount: discount,
      taxRate: taxRate,
    );

    return BookingSummaryModel(
      service: service,
      package: package,
      address: address,
      scheduledDate: date,
      timeSlot: timeSlot,
      pricing: pricing,
      productId: selectedProduct?.id,
      selectedProduct: selectedProduct,
    );
  }
}

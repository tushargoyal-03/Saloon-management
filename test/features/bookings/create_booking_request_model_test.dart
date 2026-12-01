import 'package:flutter_test/flutter_test.dart';
import 'package:prop_crm/features/addresses/data/models/address_model.dart';
import 'package:prop_crm/features/booking_summary/data/models/booking_summary_model.dart';
import 'package:prop_crm/features/booking_summary/data/models/pricing_breakdown_model.dart';
import 'package:prop_crm/features/bookings/data/models/create_booking_request_model.dart';
import 'package:prop_crm/features/branches/data/models/branch_model.dart';
import 'package:prop_crm/features/date_time/data/models/service_date_model.dart';
import 'package:prop_crm/features/date_time/data/models/time_slot_model.dart';
import 'package:prop_crm/features/payment/data/models/payment_method_model.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';

void main() {
  group('CreateBookingRequestModel & BookingSummaryModel Tests', () {
    const service = ServiceModel(
      id: 'srv_123',
      categoryId: 'cat_1',
      name: 'Hair Spa',
      description: 'Hair treatment',
      startingPrice: 500.0,
      duration: '45 mins',
    );

    const address = AddressModel(
      id: 'addr_1',
      userId: 'user_1',
      label: 'Home',
      houseNumber: '12',
      addressLine: 'Main St',
      city: 'Delhi',
      state: 'Delhi',
      pincode: '110001',
    );

    final scheduledDate = ServiceDateModel(
      date: DateTime(2026, 12, 1),
      isAvailable: true,
    );

    const timeSlot = TimeSlotModel(
      id: 'slot_1',
      startTime: '10:00 AM',
      endTime: '11:00 AM',
      isAvailable: true,
    );

    const pricing = PricingBreakdown(
      packagePrice: 500.0,
      discount: 0.0,
      taxAmount: 50.0,
      taxRate: 0.1,
      totalAmount: 550.0,
    );

    const branch = BranchModel(
      id: 'branch_999',
      name: 'City Salon',
      address: 'Downtown',
      phone: '9876543210',
    );

    test(
      'BookingSummaryModel retains allergy, service desc and product usage',
      () {
        final summary = BookingSummaryModel(
          service: service,
          address: address,
          branch: branch,
          scheduledDate: scheduledDate,
          timeSlot: timeSlot,
          pricing: pricing,
          allergies: 'Latex, harsh perfumes',
          serviceDescription: 'Layered haircut and blow dry',
          previousProductUsage: 'Loreal hair serum',
        );

        expect(summary.allergies, 'Latex, harsh perfumes');
        expect(summary.serviceDescription, 'Layered haircut and blow dry');
        expect(summary.previousProductUsage, 'Loreal hair serum');

        final json = summary.toJson();
        expect(json['allergies'], 'Latex, harsh perfumes');
        expect(json['serviceDescription'], 'Layered haircut and blow dry');
        expect(json['previousProductUsage'], 'Loreal hair serum');

        final restored = BookingSummaryModel.fromJson(json);
        expect(restored.allergies, 'Latex, harsh perfumes');
        expect(restored.serviceDescription, 'Layered haircut and blow dry');
        expect(restored.previousProductUsage, 'Loreal hair serum');
      },
    );

    test(
      'fromSummaryAndPayment creates request with individual fields and structured notes',
      () {
        final summary = BookingSummaryModel(
          service: service,
          address: address,
          branch: branch,
          scheduledDate: scheduledDate,
          timeSlot: timeSlot,
          pricing: pricing,
          specialInstructions: 'Please be gentle',
          allergies: 'Skin rashes with ammonia',
          serviceDescription: 'Organic hair color',
          previousProductUsage: 'Used herbal henna 2 months ago',
        );

        final paymentMethod = PaymentMethodModel.fromDynamic('cash');

        final request = CreateBookingRequestModel.fromSummaryAndPayment(
          summary: summary,
          paymentMethod: paymentMethod,
          branchId: branch.id,
        );

        expect(request.allergies, 'Skin rashes with ammonia');
        expect(request.serviceDescription, 'Organic hair color');
        expect(request.previousProductUsage, 'Used herbal henna 2 months ago');

        expect(request.notes, contains('Please be gentle'));
        expect(
          request.notes,
          contains('Allergies/Skin Issues: Skin rashes with ammonia'),
        );
        expect(
          request.notes,
          contains('Service Description: Organic hair color'),
        );
        expect(
          request.notes,
          contains('Previous Product Usage: Used herbal henna 2 months ago'),
        );

        final json = request.toJson();
        expect(json['allergies'], 'Skin rashes with ammonia');
        expect(json['serviceDescription'], 'Organic hair color');
        expect(json['previousProductUsage'], 'Used herbal henna 2 months ago');
        expect(json['notes'], request.notes);
        expect(json['branchId'], 'branch_999');
        expect(json['paymentMethod'], 'cash');
      },
    );

    test(
      'PricingBreakdown and CreateBookingRequestModel preserve selectedProduct price and productId',
      () {
        const product = ConsumableProduct(
          id: 'prod_loreal',
          name: 'Loreal Xtenso',
          brand: 'Loreal',
          description: 'Hair',
          addedPrice: 400.0,
          addedDuration: 15,
          price: 400.0,
        );

        final calcPricing = PricingBreakdown.calculate(
          packagePrice: 1800.0,
          productAddonPrice: product.addedPrice,
        );
        expect(calcPricing.packagePrice, 1800.0);
        expect(calcPricing.productAddonPrice, 400.0);
        expect(calcPricing.totalAmount, 2200.0);

        final summary = BookingSummaryModel(
          service: service,
          address: address,
          branch: branch,
          scheduledDate: scheduledDate,
          timeSlot: timeSlot,
          pricing: calcPricing,
          productId: product.id,
          selectedProduct: product,
        );

        final paymentMethod = PaymentMethodModel.fromDynamic('online');
        final request = CreateBookingRequestModel.fromSummaryAndPayment(
          summary: summary,
          paymentMethod: paymentMethod,
          branchId: branch.id,
          productId: '',
        );

        expect(request.productId, 'prod_loreal');
        final json = request.toJson();
        expect((json['cartItems'] as List).first['productId'], 'prod_loreal');
        expect((json['items'] as List).first['productId'], 'prod_loreal');
      },
    );
  });
}

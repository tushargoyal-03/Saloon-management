import 'package:flutter_test/flutter_test.dart';
import 'package:prop_crm/features/branches/data/models/branch_model.dart';
import 'package:prop_crm/features/branches/data/models/chair_availability_model.dart';
import 'package:prop_crm/features/branches/domain/repositories/branch_repository.dart';
import 'package:prop_crm/features/branches/presentation/providers/branch_provider.dart';
import 'package:prop_crm/features/categories/data/models/category_model.dart';
import 'package:prop_crm/features/categories/domain/repositories/category_repository.dart';
import 'package:prop_crm/features/categories/presentation/providers/category_provider.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/domain/repositories/service_repository.dart';
import 'package:prop_crm/features/services/presentation/providers/service_provider.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';

class MockBranchRepository implements BranchRepository {
  int callCount = 0;

  @override
  Future<List<BranchModel>> getBranches({
    double? lat,
    double? lng,
    double? radiusKm,
    String? city,
    String? search,
    bool activeOnly = false,
  }) async {
    callCount++;
    await Future.delayed(const Duration(milliseconds: 10));
    return [
      const BranchModel(
        id: 'branch-1',
        name: 'Main Salon',
        city: 'Mumbai',
        address: '123 Marine Drive',
        latitude: 18.9,
        longitude: 72.8,
        phone: '+919876543210',
        isActive: true,
      ),
    ];
  }

  @override
  Future<BranchModel> getBranchById(String id) async => throw UnimplementedError();

  @override
  Future<ChairAvailabilityModel> getChairAvailability({
    required String branchId,
    required String date,
    required String timeSlot,
    int? duration,
  }) async => throw UnimplementedError();
}

class MockCategoryRepository implements CategoryRepository {
  int callCount = 0;

  @override
  Future<List<CategoryModel>> getCategories() async {
    callCount++;
    await Future.delayed(const Duration(milliseconds: 10));
    return [
      const CategoryModel(
        id: 'cat-1',
        name: 'Haircut',
        description: 'Hair services',
        icon: 'hair_icon',
        isActive: true,
        displayOrder: 1,
      ),
    ];
  }

  @override
  Future<CategoryModel> getCategoryById(String id) async => throw UnimplementedError();
}

class MockServiceRepository implements ServiceRepository {
  int callCount = 0;

  @override
  Future<List<ServiceModel>> getServices({
    String? categoryId,
    String? branchId,
    String? gender,
    String? query,
  }) async {
    callCount++;
    await Future.delayed(const Duration(milliseconds: 10));
    return [
      const ServiceModel(
        id: 'srv-1',
        name: 'Haircut Deluxe',
        description: 'Premium cut',
        startingPrice: 500,
        duration: '30 mins',
        categoryId: 'cat-1',
        rating: 4.8,
        reviewCount: 20,
        image: 'http://example.com/img.png',
      ),
    ];
  }

  @override
  Future<ServiceModel> getServiceById(String id) async => throw UnimplementedError();

  @override
  Future<List<ServicePackageModel>> getPackagesByServiceId(String serviceId) async => [];

  @override
  Future<ServiceProductsResponse> getProductsForService(String serviceId) async =>
      throw UnimplementedError();
}

void main() {
  group('Provider Deduplication Guards', () {
    test('BranchProvider does not hit repository concurrently or redundantly', () async {
      final mockRepo = MockBranchRepository();
      final provider = BranchProvider(repository: mockRepo);

      // Constructor does not auto-fire un-awaited call
      expect(mockRepo.callCount, equals(0));

      // Trigger multiple concurrent calls
      await Future.wait([
        provider.loadBranches(),
        provider.loadBranches(),
        provider.loadBranches(),
      ]);

      expect(mockRepo.callCount, equals(1));

      // Trigger another load without forceRefresh
      await provider.loadBranches();
      expect(mockRepo.callCount, equals(1));

      // Force refresh increments call count
      await provider.loadBranches(forceRefresh: true);
      expect(mockRepo.callCount, equals(2));
    });

    test('CategoryProvider does not hit repository concurrently or redundantly', () async {
      final mockRepo = MockCategoryRepository();
      final provider = CategoryProvider(repository: mockRepo);

      // Concurrent calls
      await Future.wait([
        provider.fetchCategories(),
        provider.fetchCategories(),
      ]);

      expect(mockRepo.callCount, equals(1));

      // Cached call
      await provider.fetchCategories();
      expect(mockRepo.callCount, equals(1));

      // Force refresh
      await provider.fetchCategories(forceRefresh: true);
      expect(mockRepo.callCount, equals(2));
    });

    test('ServiceProvider does not hit repository concurrently or redundantly', () async {
      final mockRepo = MockServiceRepository();
      final provider = ServiceProvider(repository: mockRepo);

      // Concurrent calls
      await Future.wait([
        provider.fetchServices(categoryId: 'cat-1'),
        provider.fetchServices(categoryId: 'cat-1'),
      ]);

      expect(mockRepo.callCount, equals(1));

      // Repeated call with same query/category
      await provider.fetchServices(categoryId: 'cat-1');
      expect(mockRepo.callCount, equals(1));

      // Changing category triggers a call
      await provider.fetchServices(categoryId: 'cat-2');
      expect(mockRepo.callCount, equals(2));
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prop_crm/core/constants/api_constants.dart';
import 'package:prop_crm/core/networking/api_client.dart';
import 'package:prop_crm/features/services/data/datasources/service_products_remote_data_source.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';
import 'package:prop_crm/features/services/domain/repositories/service_repository.dart';
import 'package:prop_crm/features/services/presentation/providers/service_details_provider.dart';

class FakeApiClient implements ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQueryParameters;
  dynamic responsePayload;

  @override
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    T Function(dynamic json)? fromJson,
  }) async {
    lastPath = path;
    lastQueryParameters = queryParameters;
    final data = fromJson != null ? fromJson(responsePayload) : responsePayload as T?;
    return ApiResponse<T>(
      success: true,
      message: 'OK',
      data: data,
      statusCode: 200,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeServiceRepository implements ServiceRepository {
  final List<String> requestedBranchIds = [];
  Map<String, List<ConsumableProduct>> productsByBranch = {};

  @override
  Future<ServiceProductsResponse> getProductsForService(String branchId) async {
    requestedBranchIds.add(branchId);
    return ServiceProductsResponse(
      success: true,
      products: productsByBranch[branchId] ?? [],
    );
  }

  @override
  Future<List<ServicePackageModel>> getPackagesByServiceId(String serviceId) =>
      throw UnimplementedError();

  @override
  Future<ServiceModel> getServiceById(String id) => throw UnimplementedError();

  @override
  Future<List<ServiceModel>> getServices({
    String? categoryId,
    String? branchId,
    String? gender,
    String? query,
  }) =>
      throw UnimplementedError();
}

void main() {
  group('ServiceProductsRemoteDataSourceImpl', () {
    test('calls products-for-service with branchId query parameter', () async {
      final api = FakeApiClient()
        ..responsePayload = {
          'products': [
            {
              '_id': 'prod-1',
              'name': 'Keratin Serum',
              'brand': 'Loreal',
              'category': 'Hair Care',
              'servicePriceModifier': 250,
              'durationModifier': 10,
              'price': 899,
            },
          ],
        };
      final dataSource = ServiceProductsRemoteDataSourceImpl(apiService: api);

      final result = await dataSource.getProductsForService('branch-123');

      expect(api.lastPath, ApiConstants.productsForService);
      expect(api.lastQueryParameters, {'branchId': 'branch-123'});
      expect(result.success, isTrue);
      expect(result.products.length, 1);
      expect(result.products.first.id, 'prod-1');
      expect(result.products.first.name, 'Keratin Serum');
      expect(result.products.first.brand, 'Loreal');
      expect(result.products.first.addedPrice, 250);
      expect(result.products.first.addedDuration, 10);
    });

    test('parses list payload directly', () async {
      final api = FakeApiClient()
        ..responsePayload = [
          {
            'id': 'prod-2',
            'name': 'Argan Oil',
            'brand': 'Moroccanoil',
            'servicePriceModifier': 150,
            'durationModifier': 5,
          },
        ];
      final dataSource = ServiceProductsRemoteDataSourceImpl(apiService: api);

      final result = await dataSource.getProductsForService('branch-456');

      expect(api.lastQueryParameters, {'branchId': 'branch-456'});
      expect(result.products.length, 1);
      expect(result.products.first.id, 'prod-2');
      expect(result.products.first.name, 'Argan Oil');
    });

    test('throws ArgumentError when branchId is empty', () async {
      final api = FakeApiClient();
      final dataSource = ServiceProductsRemoteDataSourceImpl(apiService: api);

      expect(
        () => dataSource.getProductsForService('   '),
        throwsArgumentError,
      );
    });
  });

  group('ServiceDetailsProvider.fetchProductsForService', () {
    test('caches per branchId and re-fetches when branchId changes', () async {
      final repo = FakeServiceRepository()
        ..productsByBranch = {
          'branch-1': [
            const ConsumableProduct(
              id: 'p1',
              name: 'Product A',
              brand: 'Brand A',
              description: '',
              addedPrice: 100,
              addedDuration: 5,
              price: 500,
            ),
          ],
          'branch-2': [
            const ConsumableProduct(
              id: 'p2',
              name: 'Product B',
              brand: 'Brand B',
              description: '',
              addedPrice: 200,
              addedDuration: 15,
              price: 700,
            ),
          ],
        };
      final provider = ServiceDetailsProvider(repository: repo);

      await provider.fetchProductsForService('branch-1');
      expect(repo.requestedBranchIds, ['branch-1']);
      expect(provider.products.map((p) => p.id), ['p1']);

      provider.selectProduct(provider.products.first);
      expect(provider.selectedProduct?.id, 'p1');

      // Same branchId should use cached state without another call.
      await provider.fetchProductsForService('branch-1');
      expect(repo.requestedBranchIds, ['branch-1']);

      // Switching branchId should fetch again and clear previous selection.
      await provider.fetchProductsForService('branch-2');
      expect(repo.requestedBranchIds, ['branch-1', 'branch-2']);
      expect(provider.products.map((p) => p.id), ['p2']);
      expect(provider.selectedProduct, isNull);
    });
  });
}

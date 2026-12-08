import 'package:prop_crm/core/constants/api_constants.dart';
import 'package:prop_crm/core/networking/api_client.dart';

import '../models/service_products_response.dart';

abstract class ServiceProductsRemoteDataSource {
  Future<ServiceProductsResponse> getProductsForService(String branchId);
}

class ServiceProductsRemoteDataSourceImpl
    implements ServiceProductsRemoteDataSource {
  final ApiClient apiService;

  ServiceProductsRemoteDataSourceImpl({required this.apiService});

  @override
  Future<ServiceProductsResponse> getProductsForService(
    String branchId,
  ) async {
    final id = branchId.trim();

    if (id.isEmpty) {
      throw ArgumentError('Branch ID cannot be empty');
    }

    final response = await apiService.get<ServiceProductsResponse>(
      ApiConstants.productsForService,
      queryParameters: {'branchId': id},
      fromJson: (json) {
        if (json is List) {
          return ServiceProductsResponse.fromJson({
            'success': true,
            'data': {'products': json},
          });
        }

        if (json is! Map) {
          throw const FormatException('Invalid products API response format');
        }

        final map = Map<String, dynamic>.from(json);
        if (map.containsKey('products')) {
          return ServiceProductsResponse.fromJson({
            'success': true,
            'data': map,
          });
        }

        return ServiceProductsResponse.fromJson(map);
      },
    );

    if (response.data == null) {
      throw const ServerException(
        message: 'The products API returned an empty response.',
      );
    }

    if (!response.data!.success) {
      throw ServerException(
        message: response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch products for service.',
      );
    }

    return response.data!;
  }
}

import 'package:error_handling/error_handling.dart' show FailureMessages;
import 'package:flutter/foundation.dart';
import 'package:prop_crm/core/base/view_state.dart';
import 'package:prop_crm/core/networking/api_client.dart' show mapToAppFailure;

import '../../data/models/service_model.dart';
import '../../data/models/service_package_model.dart';
import '../../data/models/service_products_response.dart';
import '../../domain/repositories/service_repository.dart';

class ServiceDetailsProvider extends ChangeNotifier {
  final ServiceRepository repository;

  ServiceDetailsProvider({required this.repository});

  ViewState<ServiceModel> _serviceState = ViewState.initial();
  ViewState<ServiceProductsResponse> _productsState = ViewState.initial();

  ServicePackageModel? _selectedPackage;
  ConsumableProduct? _selectedProduct;
  String? _loadedBranchId;

  void setService(ServiceModel service) {
    _serviceState = ViewState.success(service);
    _selectedPackage = null;
    _selectedProduct = null;
    if (service.packages.isNotEmpty) {
      _selectedPackage = service.packages.first;
    }
    notifyListeners();
  }

  // Existing service state
  ViewState<ServiceModel> get serviceState => _serviceState;
  ServiceModel? get service => _serviceState.data;
  ServicePackageModel? get selectedPackage => _selectedPackage;
  ConsumableProduct? get selectedProduct => _selectedProduct;

  double get totalPrice {
    final base =
        _selectedPackage?.price ?? _serviceState.data?.startingPrice ?? 0.0;
    final add = _selectedProduct?.addedPrice ?? 0.0;
    return base + add;
  }

  int get totalDurationMinutes {
    final base = _serviceState.data?.durationInMinutes ?? 45;
    final add = _selectedProduct?.addedDuration ?? 0;
    return base + add;
  }

  bool get isLoading => _serviceState.isLoading;
  bool get hasError => _serviceState.isError;
  String? get errorMessage => _serviceState.errorMessage;

  // Products API state
  ViewState<ServiceProductsResponse> get productsState => _productsState;

  ServiceProductsResponse? get productsResponse => _productsState.data;

  List<ConsumableProduct> get products => _productsState.data?.products ?? [];

  bool get isProductsLoading => _productsState.isLoading;
  bool get hasProductsError => _productsState.isError;
  String? get productsErrorMessage => _productsState.errorMessage;

  Future<void> fetchServiceDetails(String serviceId) async {
    _serviceState = ViewState.loading();
    _selectedPackage = null;
    notifyListeners();

    try {
      final fetchedService = await repository.getServiceById(serviceId);
      _serviceState = ViewState.success(fetchedService);

      if (fetchedService.packages.isNotEmpty) {
        _selectedPackage = fetchedService.packages.first;
      }
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _serviceState = ViewState.error(
        failure.userMessage,
        statusCode: failure.statusCode,
      );
    }

    notifyListeners();
  }

  // Fetch products associated with the selected branch.
  Future<void> fetchProductsForService(
    String branchId, {
    bool forceRefresh = false,
  }) async {
    final normalizedBranchId = branchId.trim();
    if (normalizedBranchId.isEmpty) {
      _productsState = ViewState.initial();
      _selectedProduct = null;
      _loadedBranchId = null;
      notifyListeners();
      return;
    }

    if (isProductsLoading) return;
    if (!forceRefresh &&
        _productsState.isSuccess &&
        _productsState.data != null &&
        _loadedBranchId == normalizedBranchId) {
      return;
    }

    debugPrint('[SERVICE PRODUCTS] Fetch started');
    debugPrint('[SERVICE PRODUCTS] Branch ID: $normalizedBranchId');

    _productsState = ViewState.loading();
    if (_loadedBranchId != normalizedBranchId) {
      _selectedProduct = null;
    }
    notifyListeners();

    try {
      final response = await repository.getProductsForService(
        normalizedBranchId,
      );

      debugPrint('[SERVICE PRODUCTS] API success: ${response.success}');
      debugPrint(
        '[SERVICE PRODUCTS] Products returned: ${response.products.length}',
      );

      for (final product in response.products) {
        debugPrint(
          '[SERVICE PRODUCTS] Product: ${product.name}, '
          'addedPrice: ${product.addedPrice}, '
          'addedDuration: ${product.addedDuration}',
        );
      }

      _loadedBranchId = normalizedBranchId;
      _productsState = ViewState.success(response);
    } catch (e, stackTrace) {
      debugPrint('[SERVICE PRODUCTS] ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      final failure = mapToAppFailure(e, stackTrace);
      _productsState = ViewState.error(
        failure.userMessage,
        statusCode: failure.statusCode,
      );
    }

    notifyListeners();
  }

  void selectPackage(ServicePackageModel package) {
    _selectedPackage = package;
    notifyListeners();
  }

  void selectProduct(ConsumableProduct? product) {
    _selectedProduct = product;
    notifyListeners();
  }
}

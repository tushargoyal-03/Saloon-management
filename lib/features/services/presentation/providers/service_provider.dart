import 'package:error_handling/error_handling.dart' show FailureMessages;
import 'package:flutter/foundation.dart';
import 'package:prop_crm/core/base/view_state.dart';
import 'package:prop_crm/core/networking/api_client.dart' show mapToAppFailure;
import '../../data/models/service_model.dart';
import '../../domain/repositories/service_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRepository repository;

  ViewState<List<ServiceModel>> _servicesState = ViewState.initial();
  String? _currentCategoryId;
  String? _currentBranchId;
  String _currentQuery = '';

  ServiceProvider({required this.repository});

  ViewState<List<ServiceModel>> get servicesState => _servicesState;
  List<ServiceModel> get services => _servicesState.data ?? [];
  String? get currentCategoryId => _currentCategoryId;
  String? get currentBranchId => _currentBranchId;
  String get currentQuery => _currentQuery;

  bool get isLoading => _servicesState.isLoading;
  bool get hasError => _servicesState.isError;
  bool get isEmpty => _servicesState.isEmpty;
  String? get errorMessage => _servicesState.errorMessage;

  Future<void> fetchServices({
    String? categoryId,
    String? branchId,
    String? query,
    bool forceRefresh = false,
  }) async {
    if (isLoading) return;
    if (!forceRefresh &&
        _servicesState.isSuccess &&
        services.isNotEmpty &&
        _currentCategoryId == categoryId &&
        (branchId == null || _currentBranchId == branchId) &&
        (query == null || _currentQuery == query)) {
      return;
    }

    _currentCategoryId = categoryId;
    if (branchId != null) _currentBranchId = branchId;
    if (query != null) _currentQuery = query;

    _servicesState = ViewState.loading();
    notifyListeners();

    try {
      final result = await repository.getServices(
        categoryId: _currentCategoryId,
        branchId: _currentBranchId,
        query: _currentQuery.isNotEmpty ? _currentQuery : null,
      );

      if (result.isEmpty) {
        _servicesState = ViewState.empty();
      } else {
        _servicesState = ViewState.success(result);
      }
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _servicesState = ViewState.error(
        failure.userMessage,
        statusCode: failure.statusCode,
      );
    }

    notifyListeners();
  }

  Future<void> searchServices(String query) async {
    _currentQuery = query;
    await fetchServices(categoryId: _currentCategoryId, query: _currentQuery);
  }

  Future<void> clearFilter() async {
    _currentCategoryId = null;
    _currentQuery = '';
    await fetchServices();
  }
}

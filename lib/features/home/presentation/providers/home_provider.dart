import 'package:error_handling/error_handling.dart' show FailureMessages;
import 'package:flutter/foundation.dart';
import 'package:prop_crm/core/base/view_state.dart';
import 'package:prop_crm/core/networking/api_client.dart' show mapToAppFailure;
import 'package:prop_crm/features/home/data/models/events_model.dart';
import 'package:prop_crm/features/home/data/models/home_data_model.dart';
import 'package:prop_crm/features/home/domain/repositories/home_repository.dart';

class HomeProvider extends ChangeNotifier {
  final HomeRepository repository;

  ViewState<HomeDataModel> _homeState = ViewState.initial();
  ViewState<EventsModel> _eventState = ViewState.initial();
  String _currentAddress = 'Home • Indiranagar, Bengaluru';

  HomeProvider({required this.repository});

  ViewState<HomeDataModel> get homeState => _homeState;
  ViewState<EventsModel> get eventState => _eventState;
  HomeDataModel? get homeData => _homeState.data;
  EventsModel? get eventData => _eventState.data;
  String get currentAddress => _currentAddress;

  bool get isLoading => _homeState.isLoading;
  bool get hasError => _homeState.isError;
  bool get isEmpty => _homeState.isEmpty;
  String? get errorMessage => _homeState.errorMessage;

  Future<void> fetchHomeData({bool forceRefresh = false}) async {
    if (!forceRefresh && _homeState.isSuccess && homeData != null) {
      return;
    }

    _homeState = ViewState.loading();
    notifyListeners();

    try {
      final data = await repository.getHomeData();
      if (data.categories.isEmpty && data.popularServices.isEmpty) {
        _homeState = ViewState.empty();
      } else {
        _homeState = ViewState.success(data);
      }
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _homeState = ViewState.error(
        failure.userMessage,
        statusCode: failure.statusCode,
      );
    }

    notifyListeners();
  }

  Future<void> fetchEventData({bool forceRefresh = false}) async {
    if (!forceRefresh && _eventState.isSuccess && eventData != null) {
      return;
    }

    _eventState = ViewState.loading();
    notifyListeners();

    try {
      final data = await repository.getEventData();
      if (data.events?.isEmpty == true) {
        _eventState = ViewState.empty();
      } else {
        _eventState = ViewState.success(data);
      }
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _eventState = ViewState.error(
        failure.userMessage,
        statusCode: failure.statusCode,
      );
    }

    notifyListeners();
  }

  void updateLocation(String newAddress) {
    _currentAddress = newAddress;
    notifyListeners();
  }
}

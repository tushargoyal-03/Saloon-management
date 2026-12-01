import 'package:error_handling/error_handling.dart' show FailureMessages;
import 'package:flutter/foundation.dart';
import 'package:prop_crm/core/base/view_state.dart';
import 'package:prop_crm/core/networking/api_client.dart' show mapToAppFailure;
import '../../data/models/loyalty_transaction_model.dart';
import '../../data/models/loyalty_wallet_model.dart';
import '../../domain/repositories/loyalty_repository.dart';

class LoyaltyProvider extends ChangeNotifier {
  final LoyaltyRepository repository;

  LoyaltyProvider({required this.repository});

  ViewState<LoyaltyWalletModel> _walletState = ViewState.initial();
  ViewState<LoyaltyWalletModel> get walletState => _walletState;
  LoyaltyWalletModel? get wallet => _walletState.data;

  ViewState<List<LoyaltyTransactionModel>> _historyState = ViewState.initial();
  ViewState<List<LoyaltyTransactionModel>> get historyState => _historyState;
  List<LoyaltyTransactionModel> get transactions => _historyState.data ?? [];

  int _currentPage = 1;
  bool _hasMoreHistory = false;
  bool _isLoadingMore = false;
  String? _loadMoreError;

  bool get hasMoreHistory => _hasMoreHistory;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;

  bool get isLoading => _walletState.isLoading || _historyState.isLoading;

  Future<void> loadWallet() async {
    _walletState = ViewState.loading();
    notifyListeners();

    try {
      final data = await repository.getWallet();
      _walletState = ViewState.success(data);
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _walletState = ViewState.error(failure.userMessage);
    }

    notifyListeners();
  }

  Future<void> loadHistory({int page = 1, int limit = 20}) async {
    _historyState = ViewState.loading();
    _loadMoreError = null;
    notifyListeners();

    try {
      final data = await repository.getHistory(page: page, limit: limit);
      _currentPage = page;
      _hasMoreHistory = data.length >= limit;
      _historyState = ViewState.success(data);
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _historyState = ViewState.error(failure.userMessage);
    }

    notifyListeners();
  }

  Future<void> loadMoreHistory({int limit = 20}) async {
    if (_isLoadingMore || !_hasMoreHistory || _historyState.isLoading) return;

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final moreData = await repository.getHistory(page: nextPage, limit: limit);
      _currentPage = nextPage;
      _hasMoreHistory = moreData.length >= limit;
      _historyState = ViewState.success([...transactions, ...moreData]);
    } catch (e, st) {
      final failure = mapToAppFailure(e, st);
      _loadMoreError = failure.userMessage;
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await Future.wait([loadWallet(), loadHistory()]);
  }
}

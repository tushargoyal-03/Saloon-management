import 'package:error_handling/error_handling.dart' show FailureMessages;
import 'package:flutter/foundation.dart';
import 'package:prop_crm/core/networking/api_client.dart' show mapToAppFailure;
import '../../data/models/referral_model.dart';
import '../../domain/repositories/referral_repository.dart';

class ReferralProvider extends ChangeNotifier {
  final ReferralRepository repository;

  ReferralInfoModel? _referralInfo;
  List<ReferralHistoryItem> _history = [];
  bool _isLoading = false;
  bool _isApplying = false;
  String? _errorMessage;
  String? _successMessage;

  ReferralProvider({required this.repository});

  ReferralInfoModel? get referralInfo => _referralInfo;
  List<ReferralHistoryItem> get history => _history;
  bool get isLoading => _isLoading;
  bool get isApplying => _isApplying;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> loadReferralInfo({String? fallbackCode}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final info = await repository.getReferralInfo(fallbackCode: fallbackCode);
      _referralInfo = info;
      final historyList = await repository.getReferralHistory();
      _history = historyList;
    } catch (e, st) {
      _errorMessage = mapToAppFailure(e, st).userMessage;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApplyReferralResult> applyReferralCode({
    required String code,
    String? userOwnCode,
  }) async {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) {
      return const ApplyReferralResult(
        success: false,
        message: 'Please enter a valid referral code',
      );
    }

    if (userOwnCode != null &&
        userOwnCode.trim().toUpperCase() == cleanCode) {
      const result = ApplyReferralResult(
        success: false,
        message: 'You cannot use your own referral code!',
      );
      _errorMessage = result.message;
      notifyListeners();
      return result;
    }

    _isApplying = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final result = await repository.applyReferralCode(cleanCode);
      if (result.success) {
        _successMessage = result.message;
        if (_referralInfo != null) {
          _referralInfo = _referralInfo!.copyWith(
            referredBy: cleanCode,
            hasRedeemedReferral: true,
          );
        }
      } else {
        _errorMessage = result.message;
      }
      return result;
    } catch (e, st) {
      final message = mapToAppFailure(e, st).userMessage;
      final fail = ApplyReferralResult(
        success: false,
        message: message,
      );
      _errorMessage = message;
      return fail;
    } finally {
      _isApplying = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}

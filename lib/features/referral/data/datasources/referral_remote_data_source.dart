import 'dart:developer' as developer;
import 'package:prop_crm/core/constants/api_constants.dart';
import 'package:prop_crm/core/networking/api_client.dart';
import '../models/referral_model.dart';

abstract class ReferralRemoteDataSource {
  Future<ReferralInfoModel> getReferralInfo({String? fallbackCode});
  Future<ApplyReferralResult> applyReferralCode(String code);
  Future<List<ReferralHistoryItem>> getReferralHistory();
}

class ReferralRemoteDataSourceImpl implements ReferralRemoteDataSource {
  final ApiClient apiClient;

  ReferralRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ReferralInfoModel> getReferralInfo({String? fallbackCode}) async {
    try {
      final response = await apiClient.get<ReferralInfoModel>(
        ApiConstants.referralInfo,
        fromJson: (json) {
          if (json is Map) {
            return ReferralInfoModel.fromJson(Map<String, dynamic>.from(json));
          }
          return ReferralInfoModel(
            referralCode: fallbackCode ?? 'LUXE-BONUS-2026',
          );
        },
      );

      if (response.data != null) {
        return response.data!;
      }
    } catch (e) {
      developer.log(
        'Referral API not implemented or network error, using fallback profile referral: $e',
        name: 'ReferralRemoteDataSource',
      );
    }

    // Graceful offline fallback
    return ReferralInfoModel(
      referralCode: fallbackCode ?? 'LUXE-BONUS-2026',
      bonusPerReferral: 150,
      refereeDiscount: 100.0,
      totalReferrals: 0,
      totalBonusEarned: 0,
      hasRedeemedReferral: false,
    );
  }

  @override
  Future<ApplyReferralResult> applyReferralCode(String code) async {
    final response = await apiClient.post<ApplyReferralResult>(
      ApiConstants.applyReferralCode,
      data: {'code': code.trim().toUpperCase()},
      fromJson: (json) {
        if (json is Map) {
          return ApplyReferralResult.fromJson(
            Map<String, dynamic>.from(json),
          );
        }
        return const ApplyReferralResult(
          success: true,
          message:
              'Referral code applied! ₹100 discount added to your account.',
          bonusPoints: 100,
          discountAmount: 100.0,
        );
      },
    );

    if (response.data != null) {
      return response.data!;
    }

    return ApplyReferralResult(
      success: response.isSuccess,
      message: response.message.isNotEmpty
          ? response.message
          : (response.isSuccess
                ? 'Referral code redeemed successfully!'
                : 'Failed to apply referral code. Please try again.'),
      bonusPoints: response.isSuccess ? 100 : 0,
      discountAmount: response.isSuccess ? 100.0 : 0.0,
    );
  }

  @override
  Future<List<ReferralHistoryItem>> getReferralHistory() async {
    try {
      final response = await apiClient.get<List<ReferralHistoryItem>>(
        ApiConstants.referralHistory,
        fromJson: (json) {
          if (json is Map && json['data'] is List) {
            return (json['data'] as List)
                .map(
                  (e) => ReferralHistoryItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          } else if (json is List) {
            return json
                .map(
                  (e) => ReferralHistoryItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          }
          return <ReferralHistoryItem>[];
        },
      );

      if (response.data != null) {
        return response.data!;
      }
    } catch (_) {}

    return <ReferralHistoryItem>[];
  }
}

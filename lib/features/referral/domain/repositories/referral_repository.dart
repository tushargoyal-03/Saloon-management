import '../../data/models/referral_model.dart';

abstract class ReferralRepository {
  Future<ReferralInfoModel> getReferralInfo({String? fallbackCode});
  Future<ApplyReferralResult> applyReferralCode(String code);
  Future<List<ReferralHistoryItem>> getReferralHistory();
}

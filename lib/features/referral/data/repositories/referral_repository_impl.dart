import '../../domain/repositories/referral_repository.dart';
import '../datasources/referral_remote_data_source.dart';
import '../models/referral_model.dart';

class ReferralRepositoryImpl implements ReferralRepository {
  final ReferralRemoteDataSource remoteDataSource;

  ReferralRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ReferralInfoModel> getReferralInfo({String? fallbackCode}) {
    return remoteDataSource.getReferralInfo(fallbackCode: fallbackCode);
  }

  @override
  Future<ApplyReferralResult> applyReferralCode(String code) {
    return remoteDataSource.applyReferralCode(code);
  }

  @override
  Future<List<ReferralHistoryItem>> getReferralHistory() {
    return remoteDataSource.getReferralHistory();
  }
}

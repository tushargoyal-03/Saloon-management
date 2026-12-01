import 'package:flutter_test/flutter_test.dart';
import 'package:prop_crm/core/networking/api_client.dart' show BadRequestException;
import 'package:prop_crm/features/auth/data/models/user_model.dart';
import 'package:prop_crm/features/referral/data/models/referral_model.dart';
import 'package:prop_crm/features/referral/domain/repositories/referral_repository.dart';
import 'package:prop_crm/features/referral/presentation/providers/referral_provider.dart';

class MockReferralRepository implements ReferralRepository {
  ApplyReferralResult mockResult = const ApplyReferralResult(
    success: true,
    message: 'Referral code verified! ₹100 welcome bonus applied.',
    bonusPoints: 100,
    discountAmount: 100.0,
  );

  @override
  Future<ReferralInfoModel> getReferralInfo({String? fallbackCode}) async {
    return ReferralInfoModel(
      referralCode: fallbackCode ?? 'LX-TEST-1234',
      bonusPerReferral: 150,
      refereeDiscount: 100.0,
      totalReferrals: 3,
      totalBonusEarned: 450,
      hasRedeemedReferral: false,
    );
  }

  Object? throwOnApply;

  @override
  Future<ApplyReferralResult> applyReferralCode(String code) async {
    if (throwOnApply != null) {
      throw throwOnApply!;
    }
    if (code == 'INVALID') {
      return const ApplyReferralResult(
        success: false,
        message: 'Invalid referral code. Please check and try again.',
      );
    }
    return mockResult;
  }

  @override
  Future<List<ReferralHistoryItem>> getReferralHistory() async {
    return [
      ReferralHistoryItem(
        id: 'ref_1',
        refereeName: 'Priya Sharma',
        status: 'completed',
        bonusEarned: 150,
        date: DateTime(2026, 11, 25),
      ),
    ];
  }
}

void main() {
  group('UserModel Referral Extensions Tests', () {
    test('computes deterministic effective referral code when not provided', () {
      final user = UserModel(
        id: 'usr_1',
        name: 'Sophia Reynolds',
        phone: '+91 98765 43210',
        email: 'sophia@example.com',
        isProfileComplete: true,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(user.effectiveReferralCode, equals('LX-SOPH-3210'));
    });

    test('preserves explicit referral code when provided from backend', () {
      final user = UserModel(
        id: 'usr_2',
        name: 'Sophia Reynolds',
        phone: '+91 98765 43210',
        email: 'sophia@example.com',
        isProfileComplete: true,
        referralCode: 'LUXE-VIP-777',
        referredBy: 'FRIEND100',
        referralBonus: 300,
        totalReferrals: 2,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      );

      expect(user.effectiveReferralCode, equals('LUXE-VIP-777'));
      expect(user.referredBy, equals('FRIEND100'));
      expect(user.referralBonus, equals(300));
      expect(user.totalReferrals, equals(2));

      final json = user.toJson();
      expect(json['referralCode'], equals('LUXE-VIP-777'));
      expect(json['referredBy'], equals('FRIEND100'));
      expect(json['referralBonus'], equals(300));
      expect(json['totalReferrals'], equals(2));
    });

    test('correctly parses referral fields from JSON', () {
      final json = {
        'id': 'u100',
        'name': 'Rahul Verma',
        'phone': '9876512345',
        'email': 'rahul@test.com',
        'isProfileComplete': true,
        'referralCode': 'RAHUL99',
        'referredBy': 'ALOK50',
        'referralBonus': 150,
        'totalReferrals': 1,
      };

      final parsed = UserModel.fromJson(json);
      expect(parsed.referralCode, equals('RAHUL99'));
      expect(parsed.referredBy, equals('ALOK50'));
      expect(parsed.referralBonus, equals(150));
      expect(parsed.totalReferrals, equals(1));
    });
  });

  group('ReferralInfoModel & Result Tests', () {
    test('instantiates with proper default bonus values', () {
      const model = ReferralInfoModel(referralCode: 'LX-CODE-001');
      expect(model.bonusPerReferral, equals(150));
      expect(model.refereeDiscount, equals(100.0));
      expect(model.hasRedeemedReferral, isFalse);
      expect(model.terms.length, greaterThanOrEqualTo(3));
    });

    test('serializes and deserializes accurately', () {
      final json = {
        'referralCode': 'TEST1234',
        'referralLink': 'https://luxesalon.app/ref/TEST1234',
        'bonusPerReferral': 200,
        'refereeDiscount': 150.0,
        'totalReferrals': 5,
        'totalBonusEarned': 1000,
        'referredBy': 'LEAD99',
        'hasRedeemedReferral': true,
      };

      final model = ReferralInfoModel.fromJson(json);
      expect(model.referralCode, equals('TEST1234'));
      expect(model.bonusPerReferral, equals(200));
      expect(model.refereeDiscount, equals(150.0));
      expect(model.totalReferrals, equals(5));
      expect(model.totalBonusEarned, equals(1000));
      expect(model.referredBy, equals('LEAD99'));
      expect(model.hasRedeemedReferral, isTrue);

      final exported = model.toJson();
      expect(exported['referralCode'], equals('TEST1234'));
      expect(exported['totalBonusEarned'], equals(1000));
    });
  });

  group('ReferralProvider Tests', () {
    late MockReferralRepository repository;
    late ReferralProvider provider;

    setUp(() {
      repository = MockReferralRepository();
      provider = ReferralProvider(repository: repository);
    });

    test('loads referral info successfully', () async {
      await provider.loadReferralInfo(fallbackCode: 'LX-USER-555');

      expect(provider.isLoading, isFalse);
      expect(provider.referralInfo, isNotNull);
      expect(provider.referralInfo!.referralCode, equals('LX-USER-555'));
      expect(provider.history.length, equals(1));
    });

    test('prevents self-referral when user enters their own referral code', () async {
      const ownCode = 'LX-USER-555';
      final result = await provider.applyReferralCode(
        code: 'lx-user-555',
        userOwnCode: ownCode,
      );

      expect(result.success, isFalse);
      expect(result.message, contains('cannot use your own referral code'));
      expect(provider.errorMessage, contains('cannot use your own referral code'));
    });

    test('rejects empty referral codes', () async {
      final result = await provider.applyReferralCode(
        code: '   ',
        userOwnCode: 'LX-TEST-999',
      );

      expect(result.success, isFalse);
      expect(result.message, contains('Please enter a valid referral code'));
    });

    test('successfully applies a valid friend referral code', () async {
      await provider.loadReferralInfo(fallbackCode: 'LX-USER-111');

      final result = await provider.applyReferralCode(
        code: 'FRIEND-2026',
        userOwnCode: 'LX-USER-111',
      );

      expect(result.success, isTrue);
      expect(result.bonusPoints, equals(100));
      expect(provider.referralInfo?.hasRedeemedReferral, isTrue);
      expect(provider.referralInfo?.referredBy, equals('FRIEND-2026'));
      expect(provider.successMessage, isNotNull);
    });

    test(
      'surfaces backend ApiException message through mapToAppFailure when applyReferralCode throws',
      () async {
        const apiMessage =
            'Referral codes can only be applied before your first completed appointment.';
        repository.throwOnApply = const BadRequestException(message: apiMessage);

        final result = await provider.applyReferralCode(
          code: 'FRIEND-2026',
          userOwnCode: 'LX-USER-111',
        );

        expect(result.success, isFalse);
        expect(result.message, equals(apiMessage));
        expect(provider.errorMessage, equals(apiMessage));
        expect(provider.isApplying, isFalse);
      },
    );
  });
}

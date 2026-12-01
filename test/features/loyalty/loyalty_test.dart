import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:prop_crm/features/loyalty/data/models/loyalty_transaction_model.dart';
import 'package:prop_crm/features/loyalty/data/models/loyalty_wallet_model.dart';
import 'package:prop_crm/features/loyalty/domain/repositories/loyalty_repository.dart';
import 'package:prop_crm/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:prop_crm/features/loyalty/presentation/screens/loyalty_wallet_screen.dart';

class FakeLoyaltyRepository implements LoyaltyRepository {
  LoyaltyWalletModel walletResponse = const LoyaltyWalletModel(
    loyaltyPoints: 450,
    rupeeValue: 450.0,
    lifetimeEarnedPoints: 1200,
    tier: 'Gold',
    cashbackRate: 8.0,
    maxRedemptionPercentage: 15.0,
  );

  bool failWallet = false;
  bool failHistory = false;
  bool failPage2 = false;
  int historyLimitForFullPage = 20;

  List<LoyaltyTransactionModel> page1Transactions = [
    LoyaltyTransactionModel(
      id: 'tx_1',
      type: 'EARN',
      points: 150,
      balanceAfter: 450,
      description: 'Cashback from Haircut',
      createdAt: DateTime(2026, 11, 28, 14, 30),
    ),
    LoyaltyTransactionModel(
      id: 'tx_2',
      type: 'REDEEM',
      points: -100,
      balanceAfter: 300,
      description: 'Redeemed on Facial',
      createdAt: DateTime(2026, 11, 20, 11, 0),
    ),
  ];

  List<LoyaltyTransactionModel> page2Transactions = [
    LoyaltyTransactionModel(
      id: 'tx_3',
      type: 'REFUND',
      points: 50,
      balanceAfter: 400,
      description: 'Booking cancelled refund',
      createdAt: DateTime(2026, 11, 15, 9, 15),
    ),
  ];

  @override
  Future<LoyaltyWalletModel> getWallet() async {
    if (failWallet) {
      throw Exception('Wallet network error');
    }
    return walletResponse;
  }

  @override
  Future<List<LoyaltyTransactionModel>> getHistory({
    int page = 1,
    int limit = 20,
  }) async {
    if (page == 1) {
      if (failHistory) {
        throw Exception('History network error');
      }
      if (page1Transactions.length < historyLimitForFullPage) {
        return page1Transactions;
      }
      return page1Transactions.take(limit).toList();
    }
    if (failPage2) {
      throw Exception('Page 2 error');
    }
    return page2Transactions;
  }
}

void main() {
  group('Loyalty Models', () {
    test('LoyaltyWalletModel parses direct and wrapped JSON', () {
      final direct = LoyaltyWalletModel.fromJson({
        'loyaltyPoints': 250,
        'rupeeValue': 250,
        'lifetimeEarnedPoints': 600,
        'tier': 'Silver',
        'cashbackRate': 6,
        'maxRedemptionPercentage': 12,
      });

      expect(direct.loyaltyPoints, 250);
      expect(direct.rupeeValue, 250.0);
      expect(direct.lifetimeEarnedPoints, 600);
      expect(direct.tier, 'Silver');
      expect(direct.cashbackRate, 6.0);
      expect(direct.maxRedemptionPercentage, 12.0);

      final wrapped = LoyaltyWalletModel.fromJson({
        'data': {
          'loyaltyPoints': 100,
          'tier': 'Platinum',
        },
      });

      expect(wrapped.loyaltyPoints, 100);
      expect(wrapped.rupeeValue, 100.0);
      expect(wrapped.tier, 'Platinum');

      final nestedWallet = LoyaltyWalletModel.fromJson({
        'wallet': {
          'balance': '180',
          'totalEarned': 180,
          'tierName': 'Gold',
          'cashbackPercentage': 5,
          'maxRedemptionPercent': 10,
        },
      });

      expect(nestedWallet.loyaltyPoints, 180);
      expect(nestedWallet.rupeeValue, 180.0);
      expect(nestedWallet.lifetimeEarnedPoints, 180);
      expect(nestedWallet.tier, 'Gold');
      expect(nestedWallet.cashbackRate, 5.0);
      expect(nestedWallet.maxRedemptionPercentage, 10.0);
    });

    test('LoyaltyTransactionModel parses fields and type helpers', () {
      final earn = LoyaltyTransactionModel.fromJson({
        '_id': '1',
        'type': 'EARN',
        'points': 50,
        'balanceAfter': 150,
        'description': 'Service reward',
        'createdAt': '2026-11-28T10:00:00.000Z',
      });
      expect(earn.isEarn, isTrue);
      expect(earn.isRedeem, isFalse);
      expect(earn.isRefund, isFalse);
      expect(earn.points, 50);

      final redeem = LoyaltyTransactionModel.fromJson({
        'id': '2',
        'type': 'REDEEM',
        'points': -30,
        'balanceAfter': 120,
        'description': 'Redeemed',
      });
      expect(redeem.isRedeem, isTrue);

      final refund = LoyaltyTransactionModel.fromJson({
        'id': '3',
        'type': 'REFUND',
        'points': 30,
        'balanceAfter': 150,
        'description': 'Refunded',
      });
      expect(refund.isRefund, isTrue);
    });
  });

  group('LoyaltyProvider', () {
    test('refresh loads wallet and history successfully', () async {
      final repo = FakeLoyaltyRepository();
      final provider = LoyaltyProvider(repository: repo);

      await provider.refresh();

      expect(provider.walletState.isSuccess, isTrue);
      expect(provider.wallet?.loyaltyPoints, 450);
      expect(provider.wallet?.tier, 'Gold');
      expect(provider.historyState.isSuccess, isTrue);
      expect(provider.transactions.length, 2);
      expect(provider.hasMoreHistory, isFalse);
    });

    test('loadMoreHistory appends next page when full page returned', () async {
      final repo = FakeLoyaltyRepository()
        ..historyLimitForFullPage = 2
        ..page1Transactions = [
          LoyaltyTransactionModel(
            id: 'tx_1',
            type: 'EARN',
            points: 100,
            balanceAfter: 200,
            description: 'Tx 1',
            createdAt: DateTime(2026, 11, 28),
          ),
          LoyaltyTransactionModel(
            id: 'tx_2',
            type: 'EARN',
            points: 50,
            balanceAfter: 100,
            description: 'Tx 2',
            createdAt: DateTime(2026, 11, 27),
          ),
        ];

      final provider = LoyaltyProvider(repository: repo);
      await provider.loadHistory(limit: 2);

      expect(provider.transactions.length, 2);
      expect(provider.hasMoreHistory, isTrue);

      await provider.loadMoreHistory(limit: 2);

      expect(provider.transactions.length, 3);
      expect(provider.transactions.last.id, 'tx_3');
      expect(provider.hasMoreHistory, isFalse);
    });

    test('loadHistory sets error state on failure', () async {
      final repo = FakeLoyaltyRepository()..failHistory = true;
      final provider = LoyaltyProvider(repository: repo);

      await provider.loadHistory();

      expect(provider.historyState.isError, isTrue);
      expect(provider.transactions, isEmpty);
    });
  });

  group('LoyaltyWalletScreen', () {
    Widget buildTestApp(LoyaltyProvider provider) {
      return ChangeNotifierProvider<LoyaltyProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: LoyaltyWalletScreen(),
        ),
      );
    }

    testWidgets('displays wallet summary and transactions after load', (
      tester,
    ) async {
      final repo = FakeLoyaltyRepository();
      final provider = LoyaltyProvider(repository: repo);

      await tester.pumpWidget(buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(find.text('Loyalty Rewards'), findsOneWidget);
      expect(find.text('GOLD'), findsOneWidget);
      expect(find.text('450'), findsOneWidget);
      expect(find.text('8%'), findsOneWidget);
      expect(find.text('15%'), findsOneWidget);
      expect(find.text('1200 pts'), findsOneWidget);
      expect(find.text('Cashback from Haircut'), findsOneWidget);
      expect(find.text('Redeemed on Facial'), findsOneWidget);
    });

    testWidgets('shows history error view when history fails but wallet loads', (
      tester,
    ) async {
      final repo = FakeLoyaltyRepository()..failHistory = true;
      final provider = LoyaltyProvider(repository: repo);

      await tester.pumpWidget(buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(find.text('450'), findsOneWidget);
      expect(find.text('No transactions yet. Complete appointments to earn cashback points!'), findsNothing);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}

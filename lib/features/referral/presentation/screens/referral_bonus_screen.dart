import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/referral_provider.dart';
import '../widgets/apply_referral_bottom_sheet.dart';

class ReferralBonusScreen extends StatefulWidget {
  const ReferralBonusScreen({super.key});

  @override
  State<ReferralBonusScreen> createState() => _ReferralBonusScreenState();
}

class _ReferralBonusScreenState extends State<ReferralBonusScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      context.read<ReferralProvider>().loadReferralInfo(
            fallbackCode: user?.effectiveReferralCode,
          );
    });
  }

  void _copyReferralCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    context.showSuccessSnackBar('Referral code "$code" copied to clipboard!');
  }

  void _shareReferralCode(BuildContext context, String code) {
    final message =
        'Hey! Use my referral code "$code" to get flat ₹100 OFF on your first salon appointment at Luxe Salon & Spa! Book online now.';
    Clipboard.setData(ClipboardData(text: message));
    context.showSuccessSnackBar('Invitation message copied to clipboard!');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final referralProvider = context.watch<ReferralProvider>();
    final info = referralProvider.referralInfo;

    final referralCode = user?.effectiveReferralCode ?? 'LX-LUXE-2026';
    final hasRedeemed = info?.hasRedeemedReferral ??
        (user?.referredBy != null && user!.referredBy!.isNotEmpty);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: const CustomAppBar(
        title: 'Refer & Earn Bonus',
        showBackButton: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await referralProvider.loadReferralInfo(
            fallbackCode: user?.effectiveReferralCode,
          );
        },
        color: context.appColors.primary,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Hero Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2A1635), Color(0xFF4A154B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.celebration_rounded,
                          color: Colors.amberAccent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Invite Friends, Earn Rewards',
                          style: AppTypography.titleLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Give ₹100 discount to your friends and get 150 Loyalty Bonus Points for every friend who completes their appointment.',
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white70,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Referral Code Display Card
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'YOUR EXCLUSIVE REFERRAL CODE',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.textTertiary,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: context.appColors.primary.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      referralCode,
                      style: AppTypography.displayMedium.copyWith(
                        color: context.appColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Copy Code',
                          variant: AppButtonVariant.secondary,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 16,
                            color: context.appColors.primary,
                          ),
                          onPressed: () => _copyReferralCode(context, referralCode),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          text: 'Share Link',
                          icon: const Icon(Icons.share_rounded, size: 16),
                          onPressed: () => _shareReferralCode(context, referralCode),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Referral Stats Grid
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          color: context.appColors.primary,
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${info?.totalReferrals ?? user?.totalReferrals ?? 0}',
                          style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Friends Invited',
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.stars_rounded,
                          color: Color(0xFFE65100),
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${info?.totalBonusEarned ?? user?.referralBonus ?? 0} pts',
                          style: AppTypography.titleLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFFE65100),
                          ),
                        ),
                        Text(
                          'Bonus Points Earned',
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Redeem referral code if not yet applied
            if (!hasRedeemed) ...[
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.appColors.secondaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.card_giftcard_rounded,
                        color: context.appColors.secondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Were you referred by a friend?',
                            style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Claim your ₹100 welcome bonus discount',
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppButton(
                      text: 'Add Code',
                      isFullWidth: false,
                      height: 36,
                      onPressed: () => ApplyReferralBottomSheet.show(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // How it works
            Text(
              'How It Works',
              style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            _buildStepRow(
              number: '1',
              title: 'Share Your Code',
              description: 'Send your referral code or link to friends and family.',
              icon: Icons.send_rounded,
            ),
            const SizedBox(height: 10),
            _buildStepRow(
              number: '2',
              title: 'Friend Books an Appointment',
              description: 'They get instant ₹100 OFF on checkout using your code.',
              icon: Icons.event_available_rounded,
            ),
            const SizedBox(height: 10),
            _buildStepRow(
              number: '3',
              title: 'Earn 150 Loyalty Bonus Points',
              description:
                  'Points are credited directly to your Loyalty Rewards Wallet on service completion.',
              icon: Icons.wallet_giftcard_rounded,
            ),
            const SizedBox(height: 24),

            // Terms
            Text(
              'Terms & Conditions',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: context.appColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...?info?.terms.map(
              (term) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('•  ', style: TextStyle(color: context.appColors.textTertiary)),
                    Expanded(
                      child: Text(
                        term,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textTertiary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow({
    required String number,
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.appColors.primaryLight,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: AppTypography.titleSmall.copyWith(
                color: context.appColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

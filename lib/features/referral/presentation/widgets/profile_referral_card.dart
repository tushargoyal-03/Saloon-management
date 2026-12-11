import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/referral_provider.dart';
import 'apply_referral_bottom_sheet.dart';

class ProfileReferralCard extends StatelessWidget {
  const ProfileReferralCard({super.key});

  void _copyReferralCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    context.showSuccessSnackBar('Referral code "$code" copied to clipboard!');
  }

  // void _shareReferralCode(BuildContext context, String code) {
  //   final message =
  //       'Hey! Use my referral code "$code" to get flat ₹100 OFF on your first salon visit at Luxe Salon & Spa! Book online now.';
  //   Clipboard.setData(ClipboardData(text: message));
  //   context.showSuccessSnackBar(
  //     'Invitation message copied! Ready to share with friends.',
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final referralProvider = context.watch<ReferralProvider>();

    final referralCode = user?.effectiveReferralCode ?? 'LX-LUXE-2026';
    final hasRedeemed =
        referralProvider.referralInfo?.hasRedeemedReferral ??
        (user?.referredBy != null && user!.referredBy!.isNotEmpty);
    final referredByCode =
        referralProvider.referralInfo?.referredBy ?? user?.referredBy;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: Color(0xFFFFA000),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Refer & Earn Bonus',
                      style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Invite friends & earn bonus rewards',
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: context.appColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars_rounded,
                      size: 14,
                      color: context.appColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '₹500 Bonus',
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Share your referral code. Friends get flat ₹200 OFF, and you get 500 Loyalty Bonus Points after their appointment!',
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          // Referral Code Display Container
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.appColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.appColors.primary.withValues(alpha: 0.3),
                style: BorderStyle.solid,
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR REFERRAL CODE',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.textTertiary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        referralCode,
                        style: AppTypography.titleMedium.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copy Code',
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 20,
                    color: context.appColors.primary,
                  ),
                  onPressed: () => _copyReferralCode(context, referralCode),
                ),
                // IconButton(
                //   tooltip: 'Share Code',
                //   icon: Icon(
                //     Icons.share_outlined,
                //     size: 20,
                //     color: context.appColors.primary,
                //   ),
                //   onPressed: () => _shareReferralCode(context, referralCode),
                // ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Enter Friend's Referral Code Section
          if (!hasRedeemed) ...[
            InkWell(
              onTap: () => ApplyReferralBottomSheet.show(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.appColors.secondaryLight.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: context.appColors.secondary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.redeem_rounded,
                      size: 16,
                      color: context.appColors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Have a referral code? Add code & claim ₹200',
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: context.appColors.secondary,
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Color(0xFF2E7D32),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Referred by: ${referredByCode ?? 'Partner'} (Bonus Unlocked)',
                      style: AppTypography.labelSmall.copyWith(
                        color: const Color(0xFF2E7D32),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

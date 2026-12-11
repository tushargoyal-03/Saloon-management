import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../loyalty/presentation/providers/loyalty_provider.dart';
import '../providers/referral_provider.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class ApplyReferralBottomSheet extends StatefulWidget {
  const ApplyReferralBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ApplyReferralBottomSheet(),
    );
  }

  @override
  State<ApplyReferralBottomSheet> createState() =>
      _ApplyReferralBottomSheetState();
}

class _ApplyReferralBottomSheetState extends State<ApplyReferralBottomSheet> {
  final TextEditingController _codeController = TextEditingController();
  bool _isSuccess = false;
  String _successMsg = '';
  String? _errorMsg;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleApply() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _errorMsg = 'Please enter a referral code';
      });
      return;
    }

    setState(() {
      _errorMsg = null;
    });

    final authProvider = context.read<AuthProvider>();
    final userOwnCode = authProvider.currentUser?.effectiveReferralCode;

    final referralProvider = context.read<ReferralProvider>();
    final result = await referralProvider.applyReferralCode(
      code: code,
      userOwnCode: userOwnCode,
    );

    if (!mounted) return;

    if (result.success) {
      // Refresh loyalty wallet to reflect bonus points
      try {
        context.read<LoyaltyProvider>().refresh();
      } catch (_) {}

      setState(() {
        _isSuccess = true;
        _successMsg = result.message;
        _errorMsg = null;
      });
    } else {
      setState(() {
        _errorMsg = result.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isApplying = context.watch<ReferralProvider>().isApplying;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: context.appColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (!_isSuccess) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.appColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.redeem_rounded,
                      color: context.appColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Have a Referral Code?',
                          style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Enter code to unlock welcome bonus discounts',
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Referral Code',
                hint: 'e.g. LX-ROSE-4321',
                controller: _codeController,
                prefixIcon: Icon(
                  Icons.discount_outlined,
                  color: context.appColors.primary,
                  size: 20,
                ),
              ),
              if (_errorMsg != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMsg!,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.appColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: context.appColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: Color(0xFFE65100),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Get flat ₹100 discount on your first appointment + 100 welcome bonus points!',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Apply Referral Code',
                isLoading: isApplying,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                onPressed: _handleApply,
              ),
            ] else ...[
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF2E7D32),
                    size: 48,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bonus Unlocked! 🎉',
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _successMsg,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Awesome!',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

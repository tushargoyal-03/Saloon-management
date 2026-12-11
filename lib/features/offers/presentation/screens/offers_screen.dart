import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_typography.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../data/models/coupon_model.dart';
import '../providers/offer_provider.dart';

class OffersScreen extends StatefulWidget {
  final bool isSelectionMode;
  final String? branchId;

  const OffersScreen({super.key, this.isSelectionMode = false, this.branchId});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<OfferProvider>().loadCoupons(branchId: widget.branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final offerProvider = context.watch<OfferProvider>();
    final offers = offerProvider.offers;

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: const CustomAppBar(
        title: 'Salon Offers & Coupons',
        showBackButton: true,
      ),
      body: _buildBody(offerProvider, offers),
    );
  }

  Widget _buildBody(OfferProvider offerProvider, List<CouponModel> offers) {
    // Loading state
    if (offerProvider.isLoading && offers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state
    if (offerProvider.error != null && offers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: context.appColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load offers',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                offerProvider.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.appColors.textSecondary),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'Retry',
                onPressed: () {
                  offerProvider.loadCoupons(branchId: widget.branchId);
                },
              ),
            ],
          ),
        ),
      );
    }

    // Empty state
    if (offers.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 48,
              color: context.appColors.textSecondary,
            ),
            SizedBox(height: 12),
            Text(
              'No offers available right now.',
              style: TextStyle(color: context.appColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Coupon list
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: offers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final coupon = offers[index];

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.appColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.local_offer_rounded,
                      color: context.appColors.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coupon.title,
                          style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          coupon.description,
                          style: AppTypography.bodySmall.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: context.appColors.border),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Promo code copy
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: coupon.code));
                      context.showSnackBar('Code ${coupon.code} copied!');
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: context.appColors.primaryMuted,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            coupon.code,
                            style: AppTypography.titleSmall.copyWith(
                              color: context.appColors.primary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.copy_rounded,
                            size: 14,
                            color: context.appColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Minimum bill
                  Text(
                    'Min bill: ${AppFormatters.formatCurrency(coupon.minBookingAmount)}',
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Apply button
                  if (widget.isSelectionMode)
                    AppButton(
                      text: 'Apply',
                      isFullWidth: false,
                      variant: AppButtonVariant.primary,
                      onPressed: () {
                        Navigator.of(context).pop(coupon);
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

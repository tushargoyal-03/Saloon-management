import 'package:flutter/material.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class SummaryStylistChairCard extends StatelessWidget {
  final String? stylistName;
  final String? chairNumber;
  final VoidCallback? onEdit;

  const SummaryStylistChairCard({
    super.key,
    this.stylistName,
    this.chairNumber,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStylist = stylistName?.isNotEmpty == true
        ? stylistName!
        : 'Any Available Stylist';
    final effectiveChair = chairNumber?.isNotEmpty == true
        ? chairNumber!
        : 'Auto-Assigned Chair';

    return AppCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: context.appColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.content_cut_rounded,
                      size: 16,
                      color: context.appColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Stylist & Chair',
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (onEdit != null)
                GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 2.0,
                    ),
                    child: Text(
                      'Change',
                      style: AppTypography.labelLarge.copyWith(
                        color: context.appColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: context.appColors.borderSubtle, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              // Stylist info
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: context.appColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 20,
                        color: context.appColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hairstylist',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textTertiary,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            effectiveStylist,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.appColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                width: 1,
                height: 32,
                color: context.appColors.borderSubtle,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),

              // Chair info
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: context.appColors.secondaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chair_alt_rounded,
                        size: 20,
                        color: context.appColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Salon Station',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textTertiary,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            effectiveChair,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.appColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

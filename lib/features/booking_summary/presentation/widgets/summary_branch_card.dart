import 'package:flutter/material.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../branches/data/models/branch_model.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class SummaryBranchCard extends StatelessWidget {
  final BranchModel branch;
  final VoidCallback? onEdit;

  const SummaryBranchCard({super.key, required this.branch, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
                      Icons.storefront_rounded,
                      size: 18,
                      color: context.appColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Salon Branch Location',
                    style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (onEdit != null)
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    'Change',
                    style: AppTypography.labelLarge.copyWith(
                      color: context.appColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            branch.name,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 15,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  branch.address,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 14,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                'Open ${branch.formattedHours}',
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.phone_outlined,
                size: 14,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                branch.phone,
                style: AppTypography.labelSmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

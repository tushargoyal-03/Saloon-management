import 'package:flutter/material.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../data/models/branch_model.dart';

class BranchCard extends StatelessWidget {
  final BranchModel branch;
  final bool isSelected;
  final VoidCallback onTap;

  const BranchCard({
    super.key,
    required this.branch,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      onTap: onTap,
      border: BorderSide(
        color: isSelected
            ? colors.primary
            : (branch.isActive ? colors.border : colors.errorLight),
        width: isSelected ? 2.0 : 1.0,
      ),
      hasShadow: isSelected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Image and Status
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                AppNetworkImage(
                  imageUrl: branch.imageUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.storefront_rounded,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: branch.isActive
                      ? AppBadge(
                          label: 'OPEN',
                          textColor: colors.success,
                          backgroundColor: colors.successLight,
                        )
                      : AppBadge(
                          label: 'DEACTIVATED',
                          textColor: colors.error,
                          backgroundColor: colors.errorLight,
                        ),
                ),
                if (isSelected)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: colors.onPrimary,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'SELECTED',
                            style: AppTypography.labelSmall.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Name and Rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  branch.name,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: branch.isActive
                        ? colors.textPrimary
                        : colors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.warningLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: colors.warning,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      branch.rating.toStringAsFixed(1),
                      style: AppTypography.labelSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  branch.address,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Hours and Phone
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 14,
                color: colors.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                branch.formattedHours,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.phone_outlined,
                size: 14,
                color: colors.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                branch.phone,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Amenities Wrap
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: branch.amenities.take(3).map((amenity) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  amenity,
                  style: AppTypography.labelSmall.copyWith(
                    color: colors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

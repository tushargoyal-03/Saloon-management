import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import '../../data/models/address_model.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class AddressCard extends StatelessWidget {
  final AddressModel address;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onSetDefault;

  const AddressCard({
    super.key,
    required this.address,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onSetDefault,
  });

  IconData _getLabelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
      case 'office':
        return Icons.business_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: (isSelectionMode && isSelected)
              ? const Color(0xFFEEF2FF)
              : context.appColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (isSelectionMode && isSelected)
                ? context.appColors.primary
                : context.appColors.border,
            width: (isSelectionMode && isSelected) ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: context.appColors.shadow,
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Label Icon, Label, Default Pill, and Selection / Edit Indicator
            Row(
              children: [
                // Label Icon inside container
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (isSelectionMode && isSelected)
                        ? context.appColors.primaryLight
                        : context.appColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getLabelIcon(address.label),
                    size: 16,
                    color: context.appColors.primary,
                  ),
                ),
                const SizedBox(width: 8),

                // Label Text
                Text(
                  address.label,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: (isSelectionMode && isSelected)
                        ? context.appColors.primary
                        : context.appColors.textPrimary,
                  ),
                ),

                // Default Pill
                if (address.isDefault) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'Default',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],

                const Spacer(),

                // Selection checkmark or radio
                if (isSelectionMode)
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: isSelected
                        ? context.appColors.primary
                        : context.appColors.textTertiary,
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // House number & Street
            Text(
              address.shortAddress,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: context.appColors.textPrimary,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            // Landmark (if present)
            if (address.landmark != null &&
                address.landmark!.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                'Near ${address.landmark!.trim()}',
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],

            const SizedBox(height: 2),

            // Locality summary (City, State, Pincode)
            Text(
              address.localitySummary,
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 10),
            Divider(height: 1, color: context.appColors.border),
            const SizedBox(height: 6),

            // Actions Row: Edit, Set as Default, Delete
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!address.isDefault && onSetDefault != null) ...[
                  TextButton(
                    onPressed: onSetDefault,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Make Default',
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                if (onEdit != null) ...[
                  TextButton.icon(
                    onPressed: onEdit,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: context.appColors.textSecondary,
                    ),
                    label: Text(
                      'Edit',
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],

                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.error,
                    ),
                    splashRadius: 18,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Delete address',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

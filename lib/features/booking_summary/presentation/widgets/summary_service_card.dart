import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/widgets/app_card.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import 'package:prop_crm/features/services/data/models/service_model.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class SummaryServiceCard extends StatelessWidget {
  final ServiceModel service;
  final ServicePackageModel? package;
  final ConsumableProduct? selectedProduct;

  const SummaryServiceCard({
    super.key,
    required this.service,
    this.package,
    this.selectedProduct,
  });

  @override
  Widget build(BuildContext context) {
    final packageName = package?.name ?? 'Standard Service';

    final duration = (package?.duration.isNotEmpty ?? false)
        ? package!.duration
        : service.duration;

    return AppCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Service Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 68,
              height: 68,
              child: AppNetworkImage(
                imageUrl: service.image,
                fit: BoxFit.cover,
                fallbackIcon: Icons.cleaning_services_rounded,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Service & Package Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Service Title
                Text(
                  service.name,
                  style: AppTypography.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.appColors.textPrimary,
                    fontSize: 15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Selected Package Name or Standard Service
                Text(
                  packageName,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (selectedProduct != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Product: ${selectedProduct!.name}${selectedProduct!.brand.isNotEmpty ? ' (${selectedProduct!.brand})' : ''}',
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),

                // Duration & Rating Row
                Row(
                  children: [
                    // Duration pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 13,
                            color: context.appColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            duration,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11,
                              color: context.appColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Rating pill if available
                    if (service.rating > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              service.rating.toStringAsFixed(1),
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF92400E),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

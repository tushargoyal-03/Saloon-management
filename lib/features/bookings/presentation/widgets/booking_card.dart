import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/widgets/app_card.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import '../../data/models/booking_model.dart';
import 'booking_status_badge.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const BookingCard({super.key, required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final locationText = [
      if (booking.address.addressLine.isNotEmpty) booking.address.addressLine,
      if (booking.address.city.isNotEmpty) booking.address.city,
    ].join(', ');

    return AppCard(
      onTap: onTap,
      backgroundColor: context.appColors.surface,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header: Service Thumbnail + Service Name + Package + Status Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AppNetworkImage(
                  imageUrl: booking.service.image,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  fallbackIcon: Icons.spa_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.service.name,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${booking.package.name} • ${booking.package.duration}',
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              BookingStatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 12),

          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: 12),

          // 3. Date & Time Row
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  booking.formattedSchedule,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 4. Locality & City Row
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 15,
                color: context.appColors.textTertiary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  locationText.isNotEmpty ? locationText : 'Address details',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Divider(height: 1, color: context.appColors.borderSubtle),
          const SizedBox(height: 12),

          // 5. Footer: Price & View Details Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Amount',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.textTertiary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppFormatters.formatCurrency(booking.pricing.totalAmount),
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.appColors.primary,
                    ),
                  ),
                ],
              ),
              Row(
                // mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'View Details',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: context.appColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

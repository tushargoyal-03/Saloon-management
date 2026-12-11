import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/widgets/app_card.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class PaymentAmountCard extends StatelessWidget {
  final double amount;
  final String? serviceName;
  final String? packageName;

  const PaymentAmountCard({
    super.key,
    required this.amount,
    this.serviceName,
    this.packageName,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 14,
      padding: const EdgeInsets.all(18.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amount to Pay',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppFormatters.formatCurrency(amount),
                    style: AppTypography.priceLarge.copyWith(
                      color: context.appColors.primary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.appColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.receipt_rounded,
                  color: context.appColors.primary,
                  size: 22,
                ),
              ),
            ],
          ),
          if (serviceName != null && serviceName!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: context.appColors.border),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.cleaning_services_rounded,
                  size: 14,
                  color: context.appColors.textTertiary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    packageName != null
                        ? '$serviceName • $packageName'
                        : serviceName!,
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

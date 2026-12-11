import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/widgets/app_button.dart';
import 'package:prop_crm/core/widgets/app_error_view.dart';
import 'package:prop_crm/core/widgets/app_loading_indicator.dart';
import 'package:prop_crm/core/widgets/custom_app_bar.dart';
import 'package:prop_crm/features/auth/presentation/providers/auth_provider.dart';
import 'package:prop_crm/features/booking_summary/data/models/booking_summary_model.dart';
import 'package:prop_crm/features/booking_summary/presentation/providers/booking_summary_provider.dart';
import 'package:prop_crm/features/bookings/presentation/providers/booking_provider.dart';
import 'package:prop_crm/features/payment/data/models/create_payment_model.dart';
import 'package:prop_crm/features/payment/data/models/create_payment_request_model.dart';
import 'package:prop_crm/features/payment/data/models/payment_method_model.dart';
import 'package:provider/provider.dart';

import '../providers/payment_provider.dart';
import '../widgets/payment_amount_card.dart';
import '../widgets/payment_method_tile.dart';
import '../widgets/payment_security_note.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class PaymentScreen extends StatefulWidget {
  final BookingSummaryModel? bookingSummary;

  const PaymentScreen({super.key, this.bookingSummary});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePayment();
    });
  }

  void _initializePayment() {
    final paymentProvider = context.read<PaymentProvider>();

    BookingSummaryModel? summary = widget.bookingSummary;

    if (summary == null) {
      try {
        summary = context.read<BookingSummaryProvider>().summary;
      } catch (_) {}
    }

    if (summary != null) {
      paymentProvider.setBookingSummary(summary);
    }

    paymentProvider.loadPaymentMethods(forceRefresh: true);
  }

  Future<CreatePayment?> _confirmPayment(BookingSummaryModel summary) async {
    final paymentProvider = context.read<PaymentProvider>();
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    // Use authentic customer profile data; never hardcode
    final customerName = (user?.name != null && user!.name.trim().isNotEmpty)
        ? user.name.trim()
        : 'Customer';
    final customerPhone = (user?.phone != null && user!.phone.trim().isNotEmpty)
        ? user.phone.trim()
        : (authProvider.currentPhone ?? '');
    final customerEmail = (user?.email != null && user!.email.trim().isNotEmpty)
        ? user.email.trim()
        : (authProvider.currentEmail ?? '');

    // Amount strictly derived from the BookingSummaryModel source of truth
    final payableAmount = summary.pricing.totalAmount;

    final request = CreatePaymentRequest(
      amount: payableAmount,
      name: customerName,
      mobileNo: customerPhone,
      emailAddress: customerEmail,
      remark: 'Booking for ${summary.service.name}',
    );

    return await paymentProvider.createPaymentOrder(request: request);
  }

  void _handleContinue() {
    final paymentProvider = context.read<PaymentProvider>();
    final summary = paymentProvider.bookingSummary;
    final selectedMethod = paymentProvider.selectedMethod;

    if (!paymentProvider.isSelectionValid ||
        summary == null ||
        selectedMethod == null) {
      return;
    }

    _showPaymentReviewSheet(context, summary, selectedMethod);
  }

  void _showPaymentReviewSheet(
    BuildContext context,
    BookingSummaryModel summary,
    PaymentMethodModel selectedMethod,
  ) {
    final bookingProvider = context.read<BookingProvider>();
    final paymentProvider = context.read<PaymentProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible:
          !bookingProvider.isCreating &&
          !paymentProvider.createPaymentState.isLoading,
      enableDrag:
          !bookingProvider.isCreating &&
          !paymentProvider.createPaymentState.isLoading,
      builder: (bottomSheetContext) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<BookingProvider>.value(
              value: bookingProvider,
            ),
            ChangeNotifierProvider<PaymentProvider>.value(
              value: paymentProvider,
            ),
          ],
          child: Consumer2<BookingProvider, PaymentProvider>(
            builder: (ctx, bp, pp, _) {
              final isBusy =
                  bp.isCreating ||
                  pp.createPaymentState.isLoading ||
                  pp.isProcessing;

              final displayError =
                  pp.createPaymentState.errorMessage ??
                  (bp.hasError ? bp.errorMessage : null);

              return Container(
                decoration: BoxDecoration(
                  color: context.appColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: EdgeInsets.only(
                  top: 20,
                  left: 20,
                  right: 20,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: context.appColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title
                      Text(
                        'Review & Confirm Booking',
                        style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary recap tile
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    summary.service.name,
                                    style: AppTypography.labelLarge.copyWith(color: context.appColors.textSecondary, fontWeight: FontWeight.w700,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  summary.package?.name ?? 'Standard Service',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: context.appColors.textTertiary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      summary.timeSlot.formattedLabel,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: context.appColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.payment_outlined,
                                      size: 14,
                                      color: context.appColors.textTertiary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      selectedMethod.title,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: context.appColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Divider(height: 16, color: context.appColors.border),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Payable Amount',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: context.appColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  AppFormatters.formatCurrency(
                                    summary.pricing.totalAmount,
                                  ),
                                  style: AppTypography.titleSmall.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: context.appColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Error message if any
                      if (displayError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: AppColors.error,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  displayError,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Confirm Booking Button
                      AppButton(
                        text: (displayError != null)
                            ? 'Retry'
                            : (selectedMethod.type.isOnline
                                  ? 'Pay & Confirm Booking'
                                  : 'Confirm Booking'),
                        isLoading: isBusy,
                        onPressed: isBusy
                            ? null
                            : () async {
                                final summaryProvider = context
                                    .read<BookingSummaryProvider>();
                                final selectedProduct =
                                    summaryProvider.selectedProduct;

                                if (selectedMethod.type.isOnline) {
                                  // ONLINE PAYMENT FLOW:
                                  // 1. Call createPaymentOrder via _confirmPayment with real amount and user info
                                  final paymentResponse = await _confirmPayment(
                                    summary,
                                  );

                                  if (!context.mounted) return;

                                  if (paymentResponse != null &&
                                      paymentResponse.data != null) {
                                    final data = paymentResponse.data!;
                                    final txnId = data.txnId;

                                    if (txnId != null &&
                                        txnId.trim().isNotEmpty) {
                                      // Dismiss bottom sheet safely
                                      Navigator.of(bottomSheetContext).pop();

                                      // Navigate to dedicated QR payment screen
                                      Navigator.of(context).pushNamed(
                                        AppRoutes.qrPayment,
                                        arguments: {
                                          'paymentData': data,
                                          'summary': summary,
                                          'selectedMethod': selectedMethod,
                                          'selectedProduct': selectedProduct,
                                        },
                                      );
                                      return;
                                    }
                                  }
                                } else {
                                  // OFFLINE PAYMENT FLOW:
                                  // Preserve existing offline flow completely
                                  final booking = await bp.createBooking(
                                    summary: summary,
                                    paymentMethod: selectedMethod,
                                    selectedProduct: selectedProduct,
                                  );

                                  if (booking != null && context.mounted) {
                                    Navigator.of(bottomSheetContext).pop();

                                    Navigator.of(
                                      context,
                                    ).pushNamedAndRemoveUntil(
                                      AppRoutes.bookingConfirmation,
                                      (route) =>
                                          route.settings.name ==
                                              AppRoutes.mainNav ||
                                          route.isFirst,
                                      arguments: {'booking': booking},
                                    );
                                  }
                                }
                              },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final summary = paymentProvider.bookingSummary;
    final payableAmount = paymentProvider.payableAmount;

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: const CustomAppBar(title: 'Payment'),
      body: Builder(
        builder: (context) {
          // Loading state
          if (paymentProvider.isLoading) {
            return _buildLoadingState();
          }

          // Error state
          if (paymentProvider.hasError) {
            return Center(
              child: AppErrorView(
                message:
                    paymentProvider.errorMessage ??
                    "Couldn't load payment options",
                onRetry: () =>
                    paymentProvider.loadPaymentMethods(forceRefresh: true),
              ),
            );
          }

          // Fallback when booking summary is missing
          if (summary == null || payableAmount <= 0) {
            return _buildIncompleteState();
          }

          final methods = paymentProvider.paymentMethods;
          final selectedMethod = paymentProvider.selectedMethod;

          // Main Payment Selection Content
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Amount Card
                PaymentAmountCard(
                  amount: payableAmount,
                  serviceName: summary.service.name,
                  packageName: summary.package?.name ?? 'Standard Service',
                ),
                const SizedBox(height: 24),

                // Section Heading
                Text(
                  'Select Payment Method',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: context.appColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),

                // Payment Method List
                if (methods.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.appColors.border),
                    ),
                    child: Text(
                      'No payment methods available right now. Please try again later.',
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...methods.map((method) {
                    final isSelected = selectedMethod?.id == method.id;

                    return PaymentMethodTile(
                      method: method,
                      isSelected: isSelected,
                      onTap: () => paymentProvider.selectPaymentMethod(method),
                    );
                  }),
                const SizedBox(height: 12),

                // Security Reassurance Note
                const PaymentSecurityNote(),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),

      // Sticky Bottom CTA Bar
      bottomNavigationBar: paymentProvider.payableAmount > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                border: Border(
                  top: BorderSide(color: context.appColors.border, width: 1.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadowMedium,
                    offset: Offset(0, -4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Payable Amount Summary
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total to Pay',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textTertiary,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(payableAmount),
                            style: AppTypography.priceLarge.copyWith(
                              color: context.appColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Primary CTA
                    Expanded(
                      flex: 6,
                      child: AppButton(
                        text: 'Continue',
                        onPressed: paymentProvider.isSelectionValid
                            ? _handleContinue
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildIncompleteState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.appColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: context.appColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Payable Amount',
              style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please complete the booking summary review before selecting a payment method.',
              style: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Return to Summary',
              isFullWidth: false,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Amount Card skeleton
          AppSkeleton(height: 96, width: double.infinity, borderRadius: 14),
          SizedBox(height: 24),

          // Heading skeleton
          AppSkeleton(height: 20, width: 180, borderRadius: 6),
          SizedBox(height: 14),

          // Method tiles skeleton
          AppSkeleton(height: 72, width: double.infinity, borderRadius: 12),
          SizedBox(height: 12),
          AppSkeleton(height: 72, width: double.infinity, borderRadius: 12),
          SizedBox(height: 12),
          AppSkeleton(height: 72, width: double.infinity, borderRadius: 12),
          SizedBox(height: 16),

          // Security note skeleton
          AppSkeleton(height: 56, width: double.infinity, borderRadius: 10),
        ],
      ),
    );
  }
}

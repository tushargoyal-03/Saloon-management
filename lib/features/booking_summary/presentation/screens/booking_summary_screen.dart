import 'package:flutter/material.dart';
import 'package:prop_crm/core/widgets/app_text_field.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/utilities/extensions.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../addresses/data/models/address_model.dart';
import '../../../branches/data/models/branch_model.dart';
import '../../../branches/presentation/providers/branch_provider.dart';
import '../../../branches/presentation/screens/branch_selection_screen.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../date_time/data/models/service_date_model.dart';
import '../../../date_time/data/models/time_slot_model.dart';
import '../../../offers/presentation/providers/offer_provider.dart';
import '../../../services/data/models/service_model.dart';
import '../../../services/data/models/service_package_model.dart';
import '../../../services/data/models/service_products_response.dart';
import '../../data/models/booking_summary_model.dart';
import '../providers/booking_summary_provider.dart';
import '../widgets/summary_branch_card.dart';
import '../widgets/summary_coupon_card.dart';
import '../widgets/summary_price_details_card.dart';
import '../widgets/summary_schedule_card.dart';
import '../widgets/summary_service_card.dart';
import '../widgets/summary_stylist_chair_card.dart';

class BookingSummaryScreen extends StatefulWidget {
  final ServiceModel? service;
  final ServicePackageModel? package;
  final AddressModel? address;
  final BranchModel? branch;
  final ServiceDateModel? scheduledDate;
  final TimeSlotModel? timeSlot;
  final BookingSummaryModel? initialSummary;
  final ConsumableProduct? selectedProduct;
  final String? stylistId;
  final String? stylistName;
  final String? chairNumber;
  final String? productId;

  const BookingSummaryScreen({
    super.key,
    this.service,
    this.package,
    this.address,
    this.branch,
    this.scheduledDate,
    this.timeSlot,
    this.initialSummary,
    this.selectedProduct,
    this.stylistId,
    this.stylistName,
    this.chairNumber,
    this.productId,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  late final TextEditingController _allergiesController;
  late final TextEditingController _serviceDescriptionController;
  late final TextEditingController _productUsageController;

  @override
  void initState() {
    super.initState();
    _allergiesController = TextEditingController(
      text: widget.initialSummary?.allergies ?? '',
    );
    _serviceDescriptionController = TextEditingController(
      text: widget.initialSummary?.serviceDescription ?? '',
    );
    _productUsageController = TextEditingController(
      text: widget.initialSummary?.previousProductUsage ?? '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSummary();
    });
  }

  @override
  void dispose() {
    _allergiesController.dispose();
    _serviceDescriptionController.dispose();
    _productUsageController.dispose();
    super.dispose();
  }

  void _initializeSummary() {
    final provider = context.read<BookingSummaryProvider>();

    if (widget.initialSummary != null) {
      final existingSummary = widget.initialSummary!;

      if (_allergiesController.text.isEmpty &&
          existingSummary.allergies != null) {
        _allergiesController.text = existingSummary.allergies!;
      }
      if (_serviceDescriptionController.text.isEmpty &&
          existingSummary.serviceDescription != null) {
        _serviceDescriptionController.text =
            existingSummary.serviceDescription!;
      }
      if (_productUsageController.text.isEmpty &&
          existingSummary.previousProductUsage != null) {
        _productUsageController.text = existingSummary.previousProductUsage!;
      }

      final selectedBranch =
          existingSummary.branch ??
          widget.branch ??
          context.read<BranchProvider>().selectedBranch;

      provider.setSummary(existingSummary);

      if (selectedBranch != null && existingSummary.branch == null) {
        provider.updateBranch(selectedBranch);
      }

      debugPrint('========== INITIAL SUMMARY DEBUG ==========');
      debugPrint('Initial Branch: ${existingSummary.branch?.id}');
      debugPrint('Selected Branch: ${selectedBranch?.id}');
      debugPrint('============================================');

      return;
    }

    final service = widget.service;
    final package = widget.package;
    final scheduledDate = widget.scheduledDate;
    final timeSlot = widget.timeSlot;

    final branch =
        widget.branch ?? context.read<BranchProvider>().selectedBranch;

    debugPrint('========== SUMMARY INIT DEBUG ==========');
    debugPrint('Widget Branch ID: ${widget.branch?.id}');
    debugPrint(
      'Provider Branch ID: '
      '${context.read<BranchProvider>().selectedBranch?.id}',
    );
    debugPrint('Final Branch ID: ${branch?.id}');
    debugPrint('Package ID: ${package?.id ?? "No package selected"}');
    debugPrint('=========================================');

    // Package is optional. Service, date and time are still required.
    if (service != null && scheduledDate != null && timeSlot != null) {
      provider.setSelectedProduct(widget.selectedProduct);
      provider.loadSummary(
        service: service,
        package: package,
        address: widget.address,
        branch: branch,
        date: scheduledDate,
        timeSlot: timeSlot,
        stylistId: widget.stylistId,
        stylistName: widget.stylistName,
        chairNumber: widget.chairNumber,
        productId: widget.productId,
        selectedProduct: widget.selectedProduct,
      );
    }
  }

  void _handleEditStylistChair() {
    Navigator.of(context).pop();
  }

  Future<void> _handleEditBranch() async {
    final updatedBranch = await Navigator.of(context).push<BranchModel>(
      MaterialPageRoute(
        builder: (_) => const BranchSelectionScreen(isSelectionMode: true),
      ),
    );

    if (updatedBranch != null && mounted) {
      context.read<BookingSummaryProvider>().updateBranch(updatedBranch);
    }
  }

  Future<void> _handleEditSchedule(BookingSummaryModel summary) async {
    final branch =
        summary.branch ?? context.read<BranchProvider>().selectedBranch;

    debugPrint('========== EDIT SCHEDULE DEBUG ==========');
    debugPrint('Summary Branch: ${summary.branch?.name}');
    debugPrint('Summary Branch ID: ${summary.branch?.id}');
    debugPrint(
      'Provider Branch: '
      '${context.read<BranchProvider>().selectedBranch?.id}',
    );
    debugPrint('Final Branch ID: ${branch?.id}');
    debugPrint('==========================================');

    if (branch == null || branch.id.trim().isEmpty) {
      context.showErrorSnackBar('Please select a salon branch first.');
      return;
    }

    // Always pass service and branch details.
    // Package details are passed only when a package exists.
    final Map<String, dynamic> routeArguments = {
      'serviceId': summary.service.id,
      'serviceName': summary.service.name,
      'branchId': branch.id,
      'duration': summary.service.durationInMinutes,
    };

    if (summary.package != null) {
      routeArguments['packageId'] = summary.package!.id;
      routeArguments['packageName'] = summary.package!.name;
    }

    final updatedSchedule = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.dateTimeSelection, arguments: routeArguments);

    if (updatedSchedule is Map<String, dynamic> && mounted) {
      final date = updatedSchedule['selectedDate'] as ServiceDateModel?;
      final slot = updatedSchedule['selectedTimeSlot'] as TimeSlotModel?;

      if (date != null && slot != null) {
        context.read<BookingSummaryProvider>().updateSchedule(date, slot);
      }
    }
  }

  void _handleProceedToPayment(BookingSummaryModel summary) {
    final allergiesText = _allergiesController.text.trim();
    final serviceDescText = _serviceDescriptionController.text.trim();
    final productUsageText = _productUsageController.text.trim();

    final updatedSummary = summary.copyWith(
      allergies: allergiesText.isNotEmpty ? allergiesText : null,
      serviceDescription:
          serviceDescText.isNotEmpty ? serviceDescText : null,
      previousProductUsage:
          productUsageText.isNotEmpty ? productUsageText : null,
    );

    context.read<BookingSummaryProvider>().setSummary(updatedSummary);

    Navigator.of(
      context,
    ).pushNamed(AppRoutes.payment, arguments: {'bookingSummary': updatedSummary});
  }

  @override
  Widget build(BuildContext context) {
    final summaryProvider = context.watch<BookingSummaryProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(title: 'Review Booking'),
      body: Builder(
        builder: (context) {
          // Loading State
          if (summaryProvider.isLoading) {
            return const Center(child: AppLoadingIndicator());
          }

          // Error State
          if (summaryProvider.hasError) {
            return AppErrorView(
              message:
                  summaryProvider.errorMessage ??
                  "Couldn't load appointment summary",
              onRetry: _initializeSummary,
            );
          }

          final summary = summaryProvider.summary;

          // Incomplete State
          if (summary == null || !summary.isValid) {
            return AppEmptyState(
              title: 'Booking Details Incomplete',
              subtitle:
                  'Some required booking information is missing. '
                  'Please complete all previous steps before reviewing '
                  'the summary.',
              actionText: 'Go Back',
              onActionPressed: () => Navigator.of(context).maybePop(),
            );
          }

          // Valid Appointment Summary Review
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Service Card
                SummaryServiceCard(
                  service: summary.service,
                  package: summary.package,
                  selectedProduct: summary.selectedProduct ?? summaryProvider.selectedProduct,
                ),
                const SizedBox(height: 16),

                // Scheduled Appointment Card
                SummaryScheduleCard(
                  scheduledDate: summary.scheduledDate,
                  timeSlot: summary.timeSlot,
                  onEdit: () => _handleEditSchedule(summary),
                ),
                const SizedBox(height: 16),

                // Stylist & Chair Station Card
                SummaryStylistChairCard(
                  stylistName: summary.stylistName,
                  chairNumber: summary.chairNumber,
                  onEdit: _handleEditStylistChair,
                ),
                const SizedBox(height: 16),

                // Salon Branch Location Card
                if (summary.branch != null)
                  SummaryBranchCard(
                    branch: summary.branch!,
                    onEdit: _handleEditBranch,
                  )
                else
                  AppEmptyState(
                    title: 'Salon branch not selected',
                    subtitle: 'Please select a salon branch before continuing.',
                    actionText: 'Select Branch',
                    onActionPressed: _handleEditBranch,
                  ),
                const SizedBox(height: 16),

                // Any Allergies or Skin sensetive issues card
                AppTextField(
                  controller: _allergiesController,
                  hint: 'Any Allergies or Skin sensetive issues',
                  label: 'Any Allergies or Skin sensetive issues',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _serviceDescriptionController,
                  hint: 'Briefly describe the services you want',
                  label: 'Service Description',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _productUsageController,
                  label: 'Previous Product Usage',
                  hint:
                      'Mention any hair, skin, nail, or beauty products/services you have used before',
                ),
                const SizedBox(height: 16),

                // Coupon Card
                SummaryCouponCard(
                  appliedCoupon: summary.appliedCoupon,
                  branchId: summary.branch?.id,
                  isLoading: summaryProvider.isApplyingCoupon,
                  onApplyCoupon: (code) async {
                    await summaryProvider.applyCouponCode(
                      code,
                      bookingRepo: context.read<BookingProvider>().repository,
                      couponRepo: context.read<OfferProvider>().repository,
                    );
                  },
                  onRemoveCoupon: () async {
                    await summaryProvider.removeCoupon(
                      bookingRepo: context.read<BookingProvider>().repository,
                    );
                  },
                  errorMessage: summaryProvider.couponError,
                ),
                const SizedBox(height: 16),

                // Pricing Breakdown Card
                SummaryPriceDetailsCard(pricing: summary.pricing),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),

      // Sticky Bottom CTA Bar
      bottomNavigationBar: summaryProvider.isValid
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowMedium,
                    offset: Offset(0, -4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Price Summary
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Amount',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(
                              summaryProvider.summary!.pricing.totalAmount,
                            ),
                            style: AppTypography.priceLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Proceed CTA
                    Expanded(
                      flex: 6,
                      child: AppButton(
                        text: 'Continue to Payment',
                        onPressed: () {
                          final currentSummary = summaryProvider.summary;

                          if (currentSummary != null) {
                            _handleProceedToPayment(currentSummary);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

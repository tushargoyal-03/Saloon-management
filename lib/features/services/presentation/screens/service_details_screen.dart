import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/widgets/app_button.dart';
import 'package:prop_crm/core/widgets/app_error_view.dart';
import 'package:prop_crm/core/widgets/app_loading_indicator.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import 'package:provider/provider.dart';
import 'package:prop_crm/features/services/data/models/service_package_model.dart';
import 'package:prop_crm/features/services/data/models/service_products_response.dart';
import 'package:prop_crm/features/branches/presentation/providers/branch_provider.dart';
import 'package:prop_crm/features/branches/presentation/screens/branch_selection_screen.dart';
import '../../data/models/service_model.dart';
import '../providers/service_details_provider.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final String serviceId;

  const ServiceDetailsScreen({super.key, required this.serviceId});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ServiceDetailsProvider>();
      final branchId = context.read<BranchProvider>().selectedBranch?.id ?? '';

      // Retrieve navigation arguments; may contain the full ServiceModel.
      final args =
          (ModalRoute.of(context)?.settings.arguments ?? {})
              as Map<String, dynamic>;
      final ServiceModel? passedService = args['service'] as ServiceModel?;

      if (passedService != null) {
        // Use the passed service data directly, avoiding the unsupported /services/:id call.
        provider.setService(passedService);
      } else {
        // Fallback to fetching from the repository if the model was not provided.
        provider.fetchServiceDetails(widget.serviceId);
      }

      // Load products for the currently selected branch.
      provider.fetchProductsForService(branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceDetailsProvider>();

    return Scaffold(
      backgroundColor: context.appColors.background,

      // ============================================================
      // STICKY BOTTOM ACTION
      // ============================================================
      bottomNavigationBar: provider.service == null
          ? null
          : _buildBottomActionBar(provider),

      body: Builder(
        builder: (context) {
          if (provider.isLoading) {
            return const Center(
              child: AppLoadingIndicator(message: 'Loading service...'),
            );
          }

          if (provider.hasError) {
            return AppErrorView(
              message:
                  provider.errorMessage ?? 'Could not load service details',
              onRetry: () {
                provider.fetchServiceDetails(widget.serviceId);
              },
            );
          }

          final service = provider.service;

          if (service == null) {
            return const AppErrorView(message: 'Service not found');
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ======================================================
              // HERO IMAGE
              // ======================================================
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: context.appColors.surface,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                automaticallyImplyLeading: false,

                leading: _buildCircleAction(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),

                actions: [
                  _buildCircleAction(
                    icon: _isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: _isFavorite
                        ? AppColors.error
                        : context.appColors.textPrimary,
                    onTap: () {
                      setState(() {
                        _isFavorite = !_isFavorite;
                      });
                    },
                  ),
                  const SizedBox(width: 12),
                ],

                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppNetworkImage(
                        imageUrl: service.image,
                        width: double.infinity,
                        height: 280,
                        fit: BoxFit.cover,
                        borderRadius: 0,
                      ),

                      // Bottom gradient
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.15),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.45),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),

                      // Image badge
                      Positioned(
                        left: 16,
                        bottom: 18,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 15,
                                color: context.appColors.secondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Luxe Salon Certified',
                                style: AppTypography.labelSmall.copyWith(
                                  color: Colors.white,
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
              ),

              // ======================================================
              // SERVICE INFORMATION
              // ======================================================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ------------------------------------------------
                      // TITLE
                      // ------------------------------------------------
                      Text(
                        service.name,
                        style: AppTypography.displayMedium.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: context.appColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // ------------------------------------------------
                      // RATING + REVIEWS + TIME
                      // ------------------------------------------------
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  service.rating.toStringAsFixed(1),
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          Text(
                            '${service.reviewCount} reviews',
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),

                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 9),
                            child: Text(
                              '•',
                              style: TextStyle(color: context.appColors.textTertiary),
                            ),
                          ),

                          Icon(
                            Icons.schedule_outlined,
                            size: 16,
                            color: context.appColors.textSecondary,
                          ),

                          const SizedBox(width: 4),

                          Text(
                            service.duration,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),

                      // Branch Selection Context
                      Consumer<BranchProvider>(
                        builder: (context, branchProv, _) {
                          final currentBranch =
                              branchProv.selectedBranch?.name ??
                              'Downtown Luxury Lounge';
                          return Container(
                            margin: const EdgeInsets.only(top: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: context.appColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: context.appColors.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: InkWell(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const BranchSelectionScreen(
                                      isSelectionMode: true,
                                    ),
                                  ),
                                );
                                if (!context.mounted) return;
                                final newBranchId = context
                                    .read<BranchProvider>()
                                    .selectedBranch
                                    ?.id;
                                if (newBranchId != null &&
                                    newBranchId.isNotEmpty) {
                                  context
                                      .read<ServiceDetailsProvider>()
                                      .fetchProductsForService(newBranchId);
                                }
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.storefront_rounded,
                                    size: 18,
                                    color: context.appColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Available at Salon Branch',
                                          style: AppTypography.labelSmall.copyWith(color: context.appColors.textTertiary)
                                              .copyWith(
                                                color: context.appColors.textTertiary,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$currentBranch (Change)',
                                          style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary)
                                              .copyWith(
                                                color: context.appColors.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 12,
                                    color: context.appColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      // ------------------------------------------------
                      // PRICE
                      // ------------------------------------------------
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Starting at ',
                            style: AppTypography.bodyMedium.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                          ),
                          Text(
                            AppFormatters.formatCurrency(service.startingPrice),
                            style: AppTypography.priceLarge.copyWith(
                              color: context.appColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      _buildDivider(),

                      const SizedBox(height: 24),

                      // =================================================
                      // WHAT YOU'LL GET
                      // =================================================
                      Text(
                        "What you'll get",
                        style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 14),
                      _buildIncludedGrid(),

                      const SizedBox(height: 24),

                      // =================================================
                      // ABOUT SERVICE
                      // =================================================
                      Text(
                        'About this service',
                        style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Text(
                        service.description,
                        style: AppTypography.bodyMedium.copyWith(
                          color: context.appColors.textSecondary,
                          height: 1.55,
                        ),
                      ),

                      const SizedBox(height: 26),

                      _buildDivider(),

                      const SizedBox(height: 24),

                      // =================================================
                      // PRODUCTS & ADD-ONS (BELOW ABOUT THIS SERVICE)
                      // =================================================
                      _buildProductsSection(provider),

                      // =================================================
                      // PACKAGES
                      // =================================================
                      if (service.packages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildDivider(),
                        const SizedBox(height: 24),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Choose a package',
                              style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${service.packages.length} options',
                              style: AppTypography.bodySmall.copyWith(
                                color: context.appColors.textTertiary,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        ...service.packages.map((package) {
                          final isSelected =
                              provider.selectedPackage?.id == package.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildPackageCard(
                              package: package,
                              isSelected: isSelected,
                              onTap: () {
                                provider.selectPackage(package);
                              },
                            ),
                          );
                        }),
                      ],

                      const SizedBox(height: 14),

                      // =================================================
                      // WHY SERVECRAFT
                      // =================================================
                      _buildWhyServeCraftCard(),

                      const SizedBox(height: 110),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================================================================
  // CIRCLE HEADER ACTION
  // ================================================================

  Widget _buildCircleAction({
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: iconColor ?? context.appColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  // ================================================================
  // DIVIDER
  // ================================================================

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: context.appColors.border);
  }

  // ================================================================
  // WHAT YOU'LL GET
  // ================================================================

  Widget _buildIncludedGrid() {
    final items = [
      {'icon': Icons.verified_user_outlined, 'title': 'Verified professional'},
      {
        'icon': Icons.cleaning_services_outlined,
        'title': 'Professional equipment',
      },
      {'icon': Icons.schedule_outlined, 'title': 'On-time service'},
      {'icon': Icons.support_agent_outlined, 'title': 'Service support'},
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.7,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.appColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.appColors.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  item['icon'] as IconData,
                  size: 17,
                  color: context.appColors.primary,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  item['title'] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ================================================================
  // PACKAGE CARD
  // ================================================================

  Widget _buildPackageCard({
    required ServicePackageModel package,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? context.appColors.primaryLight : context.appColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? context.appColors.primary : context.appColors.border,
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected ? context.appColors.shadowMedium : context.appColors.shadow,
                blurRadius: isSelected ? 10 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --------------------------------------------------------
              // HEADER
              // --------------------------------------------------------
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected
                        ? context.appColors.primary
                        : context.appColors.textTertiary,
                    size: 22,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          package.name,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: isSelected
                                ? context.appColors.primary
                                : context.appColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Row(
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              size: 14,
                              color: context.appColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              package.duration,
                              style: AppTypography.bodySmall.copyWith(
                                color: context.appColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  Text(
                    AppFormatters.formatCurrency(package.price),
                    style: AppTypography.priceMedium.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? context.appColors.primary
                          : context.appColors.textPrimary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              // --------------------------------------------------------
              // DESCRIPTION
              // --------------------------------------------------------
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Text(
                  package.description,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),

              // --------------------------------------------------------
              // FEATURES
              // --------------------------------------------------------
              if (package.features.isNotEmpty) ...[
                const SizedBox(height: 12),

                Divider(height: 1, color: context.appColors.border),

                const SizedBox(height: 10),

                ...package.features.map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(left: 32, bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            feature,
                            style: AppTypography.bodySmall.copyWith(
                              color: context.appColors.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // WHY SERVECRAFT
  // ================================================================

  Widget _buildWhyServeCraftCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.appColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.appColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  color: context.appColors.primary,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Why choose ServeCraft?',
                  style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildTrustItem(
            icon: Icons.person_search_outlined,
            title: 'Verified professionals',
            subtitle: 'Trusted service professionals for your home.',
          ),

          const SizedBox(height: 12),

          _buildTrustItem(
            icon: Icons.receipt_long_outlined,
            title: 'Transparent pricing',
            subtitle: 'See package pricing before you book.',
          ),

          const SizedBox(height: 12),

          _buildTrustItem(
            icon: Icons.support_agent_outlined,
            title: 'Reliable support',
            subtitle: 'We are here if you need help with your booking.',
          ),
        ],
      ),
    );
  }

  Widget _buildTrustItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: context.appColors.primary),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsSection(ServiceDetailsProvider provider) {
    final branchId = context.watch<BranchProvider>().selectedBranch?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Product Brand',
              style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (provider.products.isNotEmpty)
              Text(
                '${provider.products.length} options',
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.textTertiary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (branchId == null || branchId.isEmpty)
          Text(
            'Select a salon branch above to view available products.',
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
            ),
          )
        else if (provider.isProductsLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          )
        else if (provider.hasProductsError)
          Row(
            children: [
              Expanded(
                child: Text(
                  provider.productsErrorMessage ?? 'Could not load products.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  provider.fetchProductsForService(
                    branchId,
                    forceRefresh: true,
                  );
                },
                child: const Text('Retry'),
              ),
            ],
          )
        else if (provider.products.isNotEmpty)
          ...provider.products.map((prod) {
            final isSelected = provider.selectedProduct?.id == prod.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildProductCard(
                product: prod,
                isSelected: isSelected,
                onTap: () {
                  provider.selectProduct(isSelected ? null : prod);
                },
              ),
            );
          })
        else
          Text(
            'No additional products are available for this branch.',
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _buildProductCard({
    required ConsumableProduct product,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? context.appColors.primaryLight : context.appColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? context.appColors.primary : context.appColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTypography.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                    ),
                  ),
                  if (product.brand.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Brand: ${product.brand}',
                      style: AppTypography.bodySmall.copyWith(
                        color: context.appColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (product.addedDuration > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '+${product.addedDuration} mins duration',
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (product.addedPrice > 0)
              Text(
                '+ ${AppFormatters.formatCurrency(product.addedPrice)}',
                style: AppTypography.priceMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.appColors.primary,
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? context.appColors.primary : context.appColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // BOTTOM ACTION BAR
  // ================================================================

  Widget _buildBottomActionBar(ServiceDetailsProvider provider) {
    final service = provider.service!;

    final selectedPackage = provider.selectedPackage;

    final price = provider.totalPrice;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        border: Border(top: BorderSide(color: context.appColors.border)),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadowMedium,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // --------------------------------------------------------
            // PRICE
            // --------------------------------------------------------
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedPackage == null
                      ? 'Starting from'
                      : 'No Selected package',
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.textTertiary,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  AppFormatters.formatCurrency(price),
                  style: AppTypography.priceLarge.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: context.appColors.textPrimary,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 18),

            // --------------------------------------------------------
            // CONTINUE
            // --------------------------------------------------------
            Expanded(
              child: AppButton(
                text: 'Book Appointment',
                onPressed: () {
                  final pkg = provider.selectedPackage;

                  // Ensure a branch is selected before proceeding.
                  final branchProvider = context.read<BranchProvider>();
                  final selectedBranchId = branchProvider.selectedBranch?.id;
                  if (selectedBranchId == null) {
                    debugPrint(
                      '[SERVICE DETAILS] No branch selected, navigating to BranchSelectionScreen',
                    );
                    Navigator.of(context).pushNamed(AppRoutes.branchSelection);
                    return;
                  }
                  debugPrint(
                    '[SERVICE DETAILS] Navigating to DateTimeSelectionScreen with branchId: $selectedBranchId',
                  );
                  Navigator.of(context).pushNamed(
                    AppRoutes.dateTimeSelection,
                    arguments: {
                      'serviceId': service.id,
                      'serviceName': service.name,
                      'packageId': pkg?.id,
                      'packageName': pkg?.name,
                      'productId': provider.selectedProduct?.id,
                      'selectedProduct': provider.selectedProduct,
                      'branchId': selectedBranchId,
                      'duration': provider.totalDurationMinutes,
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

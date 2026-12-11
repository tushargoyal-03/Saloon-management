import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/constants/route_names.dart';
import 'package:prop_crm/core/utilities/formatters.dart';
import 'package:prop_crm/core/widgets/app_button.dart';
import 'package:prop_crm/core/widgets/app_loading_indicator.dart';
import 'package:prop_crm/core/widgets/app_network_image.dart';
import '../../data/models/service_model.dart';
import '../providers/service_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class ServiceSearchScreen extends StatefulWidget {
  const ServiceSearchScreen({super.key});

  @override
  State<ServiceSearchScreen> createState() => _ServiceSearchScreenState();
}

class _ServiceSearchScreenState extends State<ServiceSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ServiceProvider>().fetchServices();
      context.read<CategoryProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = context.watch<ServiceProvider>();
    final categoryProvider = context.watch<CategoryProvider>();

    final categoryNames = [
      'All',
      ...categoryProvider.categories.map((c) => c.name),
    ];

    final services = serviceProvider.services;

    final results = services.where((service) {
      final matchesQuery = _query.isEmpty ||
          service.name.toLowerCase().contains(_query.toLowerCase()) ||
          service.description.toLowerCase().contains(_query.toLowerCase());

      final matchesCategory = _selectedCategory == 'All' ||
          service.categoryId == _selectedCategory ||
          categoryProvider.categories
              .where((c) => c.name == _selectedCategory && c.id == service.categoryId)
              .isNotEmpty;

      return matchesQuery && matchesCategory;
    }).toList();

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: context.appColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: (val) => setState(() => _query = val.trim()),
            decoration: InputDecoration(
              hintText: 'Search haircut, facial, spa, manicure...',
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textTertiary,
                fontSize: 13,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: context.appColors.primary,
                size: 20,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: context.appColors.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: context.appColors.surfaceMuted,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 0,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          if (categoryNames.length > 1)
            Container(
              color: context.appColors.surface,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categoryNames.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = categoryNames[index];
                    final isSelected = _selectedCategory == cat;

                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      },
                      selectedColor: context.appColors.primary,
                      backgroundColor: context.appColors.surfaceMuted,
                      labelStyle: AppTypography.labelSmall.copyWith(
                        color: isSelected
                            ? Colors.white
                            : context.appColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? context.appColors.primary
                              : context.appColors.border,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    );
                  },
                ),
              ),
            ),

          // Result Count Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: context.appColors.background,
            child: Text(
              'Showing ${results.length} salon services',
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Results List
          Expanded(
            child: serviceProvider.isLoading
                ? const Center(child: AppLoadingIndicator())
                : results.isEmpty
                    ? _buildEmptyResults()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: results.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final service = results[index];
                          return _buildServiceCard(context, service);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceModel service) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            offset: Offset(0, 2),
            blurRadius: 10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.serviceDetails,
              arguments: {'serviceId': service.id},
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AppNetworkImage(
                    imageUrl: service.image,
                    width: 90,
                    height: 90,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.primaryLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          service.duration,
                          style: AppTypography.labelSmall.copyWith(
                            color: context.appColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.name,
                        style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.description,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppFormatters.formatCurrency(service.startingPrice),
                                style: AppTypography.priceMedium.copyWith(color: context.appColors.primary, fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    service.rating.toString(),
                                    style: AppTypography.labelSmall.copyWith(
                                      color: context.appColors.textTertiary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          AppButton(
                            text: 'Book',
                            isFullWidth: false,
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.serviceDetails,
                                arguments: {'serviceId': service.id},
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.appColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 48,
                color: context.appColors.textTertiary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No Services Found',
              style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _query.isEmpty
                  ? 'No services currently available.'
                  : 'We could not find any salon services matching "$_query". Try browsing categories or checking spelling.',
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

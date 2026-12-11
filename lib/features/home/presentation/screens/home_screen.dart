import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../bookings/data/models/booking_model.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../branches/data/models/branch_model.dart';
import '../../../branches/presentation/providers/branch_provider.dart';
import '../../../branches/presentation/screens/branch_details_screen.dart';
import '../../../branches/presentation/screens/branch_selection_screen.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../data/models/events_model.dart';
import '../providers/home_provider.dart';
import '../../../services/presentation/screens/service_listing_screen.dart';
import '../../../services/presentation/screens/service_search_screen.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _offerPageController = PageController(
    viewportFraction: 0.92,
  );
  int _currentOfferPage = 0;
  Timer? _offerTimer;

  // Realistic mock offers
  final List<Map<String, String>> _mockOffers = [
    {
      'title': '20% OFF on Hair Services',
      'code': 'LUXE20',
      'subtitle': 'Valid on haircuts, balayage, and organic styling',
      'gradientStart': '0xFF8B5A42',
      'gradientEnd': '0xFF1C1917',
      'tag': 'MOST POPULAR',
    },
    {
      'title': 'Weekend Spa Special',
      'code': 'RELAX500',
      'subtitle': 'Flat ₹500 OFF on Moroccan Argan and detox therapies',
      'gradientStart': '0xFFB88E58',
      'gradientEnd': '0xFF2B211B',
      'tag': 'WEEKEND ONLY',
    },
    {
      'title': 'New Client Radiance Offer',
      'code': 'FIRSTGLOW',
      'subtitle': 'Flat ₹200 OFF on all Hydra Medi-Facials & skin glow',
      'gradientStart': '0xFF9E654C',
      'gradientEnd': '0xFF2D2328',
      'tag': 'EXCLUSIVE',
    },
  ];

  // Salon Categories
  final List<Map<String, dynamic>> _categories = [
    {
      'title': 'Hair',
      'image':
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=400',
      'icon': Icons.content_cut_rounded,
    },
    {
      'title': 'Skin',
      'image':
          'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=400',
      'icon': Icons.face_retouching_natural_rounded,
    },
    {
      'title': 'Makeup',
      'image':
          'https://images.unsplash.com/photo-1487412720507-e7ab37603c6f?w=400',
      'icon': Icons.auto_awesome_rounded,
    },
    {
      'title': 'Spa',
      'image':
          'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=400',
      'icon': Icons.spa_rounded,
    },
    {
      'title': 'Nails',
      'image':
          'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=400',
      'icon': Icons.brush_rounded,
    },
  ];

  // Popular Services
  // final List<Map<String, dynamic>> _popularServices = [
  //   {
  //     'id': 'srv_exec_haircut',
  //     'name': 'Executive Haircut & Styling',
  //     'price': 499.0,
  //     'duration': '45 mins',
  //     'rating': 4.9,
  //     'reviews': 380,
  //     'image':
  //         'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600',
  //     'category': 'Hair',
  //   },
  //   {
  //     'id': 'srv_women_haircut',
  //     'name': 'Signature Cut & Blow Dry',
  //     'price': 899.0,
  //     'duration': '60 mins',
  //     'rating': 4.8,
  //     'reviews': 295,
  //     'image':
  //         'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=600',
  //     'category': 'Hair',
  //   },
  //   {
  //     'id': 'srv_hydra_facial',
  //     'name': 'Hydra Medi-Facial & Glow',
  //     'price': 1799.0,
  //     'duration': '60 mins',
  //     'rating': 4.9,
  //     'reviews': 510,
  //     'image':
  //         'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=600',
  //     'category': 'Skin',
  //   },
  //   {
  //     'id': 'srv_moroccan_spa',
  //     'name': 'Moroccan Argan Hair Spa',
  //     'price': 1299.0,
  //     'duration': '60 mins',
  //     'rating': 4.8,
  //     'reviews': 240,
  //     'image':
  //         'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=600',
  //     'category': 'Spa',
  //   },
  //   {
  //     'id': 'srv_gel_mani_pedi',
  //     'name': 'Luxury Gel Mani & Pedi',
  //     'price': 1499.0,
  //     'duration': '75 mins',
  //     'rating': 4.8,
  //     'reviews': 190,
  //     'image':
  //         'https://images.unsplash.com/photo-1519014816548-bf5fe059798b?w=600',
  //     'category': 'Nails',
  //   },
  // ];

  @override
  void initState() {
    super.initState();
    _startOfferTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BookingProvider>().loadBookings();
        context.read<BranchProvider>().loadBranches();
        context.read<CategoryProvider>().fetchCategories();
        context.read<HomeProvider>().fetchEventData();
      }
    });
  }

  void _startOfferTimer() {
    _offerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_offerPageController.hasClients) return;
      final next = (_currentOfferPage + 1) % _mockOffers.length;
      _offerPageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _offerTimer?.cancel();
    _offerPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final userName = user?.name.isNotEmpty == true
        ? user!.name.split(' ').first
        : 'Sophia';

    final branchProvider = context.watch<BranchProvider>();
    final selectedBranch =
        branchProvider.selectedBranch ??
        (branchProvider.branches.isNotEmpty
            ? branchProvider.branches.first
            : null);

    final bookingProvider = context.watch<BookingProvider>();
    final upcomingBookings = bookingProvider.upcomingBookings;
    final upcomingBooking = upcomingBookings.isNotEmpty
        ? upcomingBookings.first
        : null;

    final categoryProvider = context.watch<CategoryProvider>();
    final apiCategories = categoryProvider.categories;

    final homeProvider = context.watch<HomeProvider>();
    final events =
        homeProvider.eventData?.events ??
        homeProvider.eventData?.data?.events ??
        const <Events>[];

    return Scaffold(
      backgroundColor: context.appColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Header (Greeting, Branch Selector, Notification, Avatar)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    // Customer Greeting & Branch
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Hello, $userName',
                                style: AppTypography.titleLarge.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                  color: context.appColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 16,
                                color: context.appColors.secondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BranchSelectionScreen(
                                    isSelectionMode: true,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: context.appColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    selectedBranch?.name ??
                                        'Downtown Luxury Lounge',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: context.appColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: context.appColors.textTertiary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Notification Icon with unread badge
                    // Stack(
                    //   children: [
                    //     IconButton(
                    //       icon: Icon(
                    //         Icons.notifications_none_rounded,
                    //         size: 24,
                    //         color: context.appColors.textPrimary,
                    //       ),
                    //       onPressed: () {
                    //         Navigator.pushNamed(
                    //           context,
                    //           AppRoutes.notifications,
                    //         );
                    //       },
                    //     ),
                    //     Positioned(
                    //       top: 10,
                    //       right: 12,
                    //       child: Container(
                    //         width: 8,
                    //         height: 8,
                    //         decoration: BoxDecoration(
                    //           color: context.appColors.primary,
                    //           shape: BoxShape.circle,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    IconButton(
                      icon: Icon(
                        Icons.notifications_none_rounded,
                        size: 24,
                        color: context.appColors.textPrimary,
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.notifications);
                      },
                    ),

                    // Profile Avatar
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.profile);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: context.appColors.primaryLight,
                        child: Text(
                          userName.substring(0, 1).toUpperCase(),
                          style: AppTypography.titleSmall.copyWith(
                            color: context.appColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ServiceSearchScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: context.appColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: context.appColors.shadow,
                          offset: Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: context.appColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Search services, treatments, styling...',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.appColors.textTertiary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. Upcoming Appointment (if exists)
            if (upcomingBooking != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: _buildUpcomingAppointmentCard(upcomingBooking),
                ),
              ),

            // 4. Categories Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Categories',
                      style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.categories);
                      },
                      child: Text(
                        'View All',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 104,
                child: apiCategories.isNotEmpty
                    ? ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: apiCategories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final cat = apiCategories[index];
                          return _buildApiCategoryItem(cat);
                        },
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _categories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final cat = _categories[index];
                          return _buildCategoryItem(cat);
                        },
                      ),
              ),
            ),

            // 5. Offers Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_offer_rounded,
                          size: 18,
                          color: context.appColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Exclusive Salon Offers',
                          style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.offers);
                      },
                      child: Text(
                        'All Offers',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 150,
                child: PageView.builder(
                  controller: _offerPageController,
                  itemCount: _mockOffers.length,
                  onPageChanged: (idx) =>
                      setState(() => _currentOfferPage = idx),
                  itemBuilder: (context, index) {
                    final offer = _mockOffers[index];
                    return _buildOfferBanner(offer);
                  },
                ),
              ),
            ),

            // 6. Upcoming Events (Loaded dynamically from API)
            if (homeProvider.eventState.isLoading && events.isEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                  child: Text(
                    'Upcoming Events',
                    style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ] else if (events.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Upcoming Events',
                        style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '${events.length} ${events.length == 1 ? 'Event' : 'Events'}',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 262,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: events.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return _buildEventCard(event);
                    },
                  ),
                ),
              ),
            ],

            // 7. Branches Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Our Salon Lounges',
                      style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.branchSelection,
                          arguments: {'isSelectionMode': false},
                        );
                      },
                      child: Text(
                        'All Branches',
                        style: AppTypography.labelSmall.copyWith(
                          color: context.appColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final branches = branchProvider.branches
                        .where((b) => b.isActive)
                        .toList();
                    if (branches.isEmpty) return const SizedBox.shrink();
                    final branch = branches[index % branches.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildBranchHomeCard(branch),
                    );
                  },
                  childCount: branchProvider.branches
                      .where((b) => b.isActive)
                      .length
                      .clamp(0, 3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingAppointmentCard(BookingModel booking) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: context.appColors.primary.withValues(alpha: 0.3),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            offset: Offset(0, 4),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'UPCOMING APPOINTMENT',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.appColors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.appColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.bookingReference,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            booking.service.name,
            style: AppTypography.titleMedium.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.storefront_rounded,
                size: 14,
                color: context.appColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  booking.branch?.name ?? 'Downtown Luxury Lounge',
                  style: AppTypography.bodySmall.copyWith(
                    color: context.appColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color: context.appColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                '${booking.scheduledDate.dayName}, ${booking.scheduledDate.dayNumber} ${booking.scheduledDate.monthName} • ${booking.timeSlot.startTime}',
                style: AppTypography.bodySmall.copyWith(
                  color: context.appColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'View Appointment Details',
            variant: AppButtonVariant.secondary,
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.bookingDetails,
                arguments: {'bookingId': booking.id, 'booking': booking},
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildApiCategoryItem(CategoryModel cat) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.serviceListing,
          arguments: {'categoryId': cat.id, 'categoryName': cat.name},
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.appColors.border),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadow,
                    offset: Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(
                      imageUrl: cat.image,
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.spa_rounded,
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.15)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cat.name,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: context.appColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> cat) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServiceListingScreen(
              categoryId: cat['id'] as String?,
              categoryName: cat['title'] as String?,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.appColors.border),
                boxShadow: [
                  BoxShadow(
                    color: context.appColors.shadow,
                    offset: Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(imageUrl: cat['image'], fit: BoxFit.cover),
                    Container(color: Colors.black.withValues(alpha: 0.25)),
                    Center(
                      child: Icon(
                        cat['icon'] as IconData,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              cat['title'],
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 11,
                color: context.appColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferBanner(Map<String, String> offer) {
    final startColor = Color(int.parse(offer['gradientStart']!));
    final endColor = Color(int.parse(offer['gradientEnd']!));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: startColor.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  offer['tag']!,
                  style: AppTypography.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  offer['code']!,
                  style: AppTypography.labelSmall.copyWith(
                    color: context.appColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offer['title']!,
                style: AppTypography.titleMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                offer['subtitle']!,
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatEventDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return 'Date TBA';
    final parsed = DateTime.tryParse(rawDate)?.toLocal();
    if (parsed == null) return rawDate;
    return '${AppFormatters.formatShortDateWithDay(parsed)} • ${AppFormatters.formatTime(parsed)}';
  }

  Widget _buildEventCard(Events event) {
    final badgeText = (event.offerBadge?.isNotEmpty == true)
        ? event.offerBadge!
        : (event.category?.isNotEmpty == true ? event.category! : null);
    final locationText =
        event.branch?.name ?? event.location ?? 'Luxe Salon Lounge';
    final isRegistered = event.alreadyRegistered == true;
    final isOpen = event.isRegistrationOpen == true;

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
        boxShadow: [
          BoxShadow(
            color: context.appColors.shadow,
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showEventDetailsSheet(event),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Stack(
                  children: [
                    AppNetworkImage(
                      imageUrl: event.imageUrl ?? event.image,
                      height: 120,
                      width: 245,
                      fit: BoxFit.cover,
                      fallbackIcon: Icons.event_rounded,
                    ),
                    if (badgeText != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.primary.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badgeText,
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    if (event.availableSeats != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColors.surface.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${event.availableSeats} seats left',
                            style: AppTypography.labelSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              color: context.appColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title ?? 'Salon Event',
                        style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 12,
                            color: context.appColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              _formatEventDate(event.startDateTime),
                              style: AppTypography.bodySmall.copyWith(
                                color: context.appColors.textSecondary,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: context.appColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              locationText,
                              style: AppTypography.bodySmall.copyWith(
                                color: context.appColors.textTertiary,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            event.status ??
                                (isOpen ? 'Registration Open' : 'Upcoming'),
                            style: AppTypography.labelSmall.copyWith(
                              color: isOpen
                                  ? AppColors.success
                                  : context.appColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isRegistered
                                  ? AppColors.success.withValues(alpha: 0.14)
                                  : context.appColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isRegistered ? 'Registered' : 'View',
                              style: AppTypography.labelSmall.copyWith(
                                color: isRegistered
                                    ? AppColors.success
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEventDetailsSheet(Events event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AppNetworkImage(
                    imageUrl: event.imageUrl ?? event.image,
                    height: 170,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.event_rounded,
                  ),
                ),
                const SizedBox(height: 16),
                if (event.category?.isNotEmpty == true ||
                    event.offerBadge?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        if (event.category?.isNotEmpty == true)
                          Chip(
                            label: Text(event.category!),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (event.offerBadge?.isNotEmpty == true)
                          Chip(
                            label: Text(event.offerBadge!),
                            backgroundColor: context.appColors.primary.withValues(
                              alpha: 0.12,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ),
                Text(
                  event.title ?? 'Salon Event',
                  style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),

                ListTile(
                  leading: Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: context.appColors.primary,
                  ),
                  title: Text(
                    _formatEventDate(event.startDateTime),
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: context.appColors.textTertiary,
                  ),
                  title: Text(
                    event.branch?.address ??
                        event.branch?.name ??
                        event.location ??
                        'Luxe Salon Lounge',
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ),
                if (event.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 12),
                  Text(
                    event.description!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ],
                if (event.availableSeats != null ||
                    event.totalSeats != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Seats: ${event.availableSeats ?? 0} available'
                    '${event.totalSeats != null ? ' of ${event.totalSeats}' : ''}',
                    style: AppTypography.labelSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.appColors.primary,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBranchHomeCard(BranchModel branch) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.appColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BranchDetailsScreen(branch: branch),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AppNetworkImage(
                    imageUrl: branch.imageUrl,
                    width: 74,
                    height: 74,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branch.name,
                        style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        branch.address,
                        style: AppTypography.bodySmall.copyWith(
                          color: context.appColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            branch.rating.toStringAsFixed(1),
                            style: AppTypography.labelSmall.copyWith(color: context.appColors.textTertiary, fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.schedule_rounded,
                            size: 12,
                            color: context.appColors.textTertiary,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${branch.openingTime} - ${branch.closingTime}',
                            style: AppTypography.labelSmall.copyWith(
                              color: context.appColors.textTertiary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: context.appColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

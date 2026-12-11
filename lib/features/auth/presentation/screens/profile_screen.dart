import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/utilities/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../providers/auth_provider.dart';
import 'edit_profile_screen.dart';
import '../../../referral/presentation/widgets/profile_referral_card.dart';
import 'package:prop_crm/core/utilities/extensions.dart';

class ProfileScreen extends StatelessWidget {
  final bool isTab;

  const ProfileScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final displayName = user?.name.isNotEmpty == true
        ? user!.name
        : 'Sophia Reynolds';
    final displayPhone = user?.phone.isNotEmpty == true
        ? AppFormatters.formatPhone(user!.phone)
        : '+91 98765 43210';
    final displayEmail = user?.email.isNotEmpty == true
        ? user!.email
        : 'sophia.reynolds@example.com';
    final displayGender = (user?.gender != null && user!.gender!.isNotEmpty)
        ? user.gender!
        : 'Not specified';
    final displayDob = _formatDateOfBirth(user?.dateOfBirth);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: CustomAppBar(
        title: 'Customer Profile',
        showBackButton: !isTab,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            tooltip: 'Sign Out',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Profile Card Header
            AppCard(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  AppAvatar(
                    imageUrl: user?.profileImage,
                    name: displayName,
                    radius: 44,
                    badge: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: context.appColors.secondary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    displayName,
                    style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayPhone,
                    style: AppTypography.bodyMedium.copyWith(
                      color: context.appColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayEmail,
                    style: AppTypography.bodySmall.copyWith(
                      color: context.appColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Gender & DOB pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: context.appColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              displayGender,
                              style: AppTypography.labelSmall.copyWith(
                                color: context.appColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.appColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cake_outlined,
                              size: 14,
                              color: context.appColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              displayDob,
                              style: AppTypography.labelSmall.copyWith(
                                color: context.appColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Edit Profile CTA
                  AppButton(
                    text: 'Edit Profile',
                    variant: AppButtonVariant.secondary,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: context.appColors.primary,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Referral & Bonus Column Section
            const ProfileReferralCard(),
            const SizedBox(height: 20),

            // Navigation Entries Card
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: context.appColors.primary,
                      ),
                    ),
                    title: Text(
                      'My Appointments',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Upcoming, completed & cancelled visits',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.myBookings);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.secondaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 20,
                        color: context.appColors.secondary,
                      ),
                    ),
                    title: Text(
                      'Notifications',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Booking alerts, stylist updates & offers',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.notifications);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.storefront_outlined,
                        size: 20,
                        color: context.appColors.primary,
                      ),
                    ),
                    title: Text(
                      'Salon Branches',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Explore active salon lounges & locations',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.branchSelection,
                        arguments: {'isSelectionMode': false},
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.local_offer_outlined,
                        size: 20,
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    title: Text(
                      'Coupons & Offers',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Exclusive salon discounts & gift packages',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.offers);
                    },
                  ),

                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.secondaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.workspace_premium_outlined,
                        size: 20,
                        color: context.appColors.secondary,
                      ),
                    ),
                    title: Text(
                      'My Subscriptions',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Explore membership plans & exclusive benefits',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.subscriptions);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.stars_rounded,
                        size: 20,
                        color: Color(0xFFE65100),
                      ),
                    ),
                    title: Text(
                      'Loyalty Rewards',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Cashback points, tier status & passbook',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.loyaltyWallet);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        size: 20,
                        color: Color(0xFFFFA000),
                      ),
                    ),
                    title: Text(
                      'Refer & Earn Bonus',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Invite friends & earn 150 loyalty points',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.referral);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.hourglass_top_rounded,
                        size: 20,
                        color: Color(0xFF00695C),
                      ),
                    ),
                    title: Text(
                      'Branch Waitlist',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Track queue status for busy salon branches',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.waitlist);
                    },
                  ),
                  const Divider(),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.settings_outlined,
                        size: 20,
                        color: context.appColors.textSecondary,
                      ),
                    ),
                    title: Text(
                      'App Settings & Preferences',
                      style: AppTypography.titleSmall.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Language, notifications, privacy',
                      style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: context.appColors.textTertiary,
                    ),
                    onTap: () => _showSettingsSheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Logout Button
            AppButton(
              text: 'Sign Out',
              variant: AppButtonVariant.dangerOutline,
              icon: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AppColors.error,
              ),
              onPressed: () => _confirmLogout(context),
            ),
            const SizedBox(height: 20),
            Text(
              'Luxe Salon & Spa v1.0.0 (Customer App)',
              style: AppTypography.bodySmall.copyWith(
                color: context.appColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Preferences & Settings',
                style: AppTypography.titleLarge.copyWith(color: context.appColors.textPrimary, fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Appointment Reminders',
                  style: AppTypography.bodyMedium.copyWith(color: context.appColors.textSecondary),
                ),
                subtitle: Text(
                  'Receive SMS/push 2 hours before slot',
                  style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                ),
                value: true,
                activeThumbColor: context.appColors.primary,
                onChanged: (val) {},
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Promotional Offers',
                  style: AppTypography.bodyMedium.copyWith(color: context.appColors.textSecondary),
                ),
                subtitle: Text(
                  'Notifications for weekend deals & coupons',
                  style: AppTypography.bodySmall.copyWith(color: context.appColors.textTertiary),
                ),
                value: true,
                activeThumbColor: context.appColors.primary,
                onChanged: (val) {},
              ),
              const SizedBox(height: 16),
              AppButton(text: 'Done', onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out from Luxe Salon?',
      confirmText: 'Sign Out',
      isDestructive: true,
    );

    if (confirmed == true && context.mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.logout();
      if (context.mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.mobileLogin, (route) => false);
      }
    }
  }

  /// Formats Date of Birth into Indian display format (dd/MM/yyyy)
  String _formatDateOfBirth(String? dob) {
    return AppFormatters.formatDob(dob, fallback: 'Not specified');
  }
}

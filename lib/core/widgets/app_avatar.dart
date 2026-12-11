import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/app_typography.dart';
import 'package:prop_crm/core/utilities/extensions.dart';
import 'app_network_image.dart';

/// Reusable circular avatar widget that gracefully renders:
/// 1. Remote user/stylist images (with automatic URL resolution)
/// 2. Local/Base64 uploaded files
/// 3. Crisp two-letter or single-letter initials when no image exists or loading fails
class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final TextStyle? textStyle;
  final VoidCallback? onTap;
  final Border? border;
  final Widget? badge;

  const AppAvatar({
    super.key,
    required this.imageUrl,
    this.name,
    this.radius = 24.0,
    this.backgroundColor,
    this.textColor,
    this.textStyle,
    this.onTap,
    this.border,
    this.badge,
  });

  String _getInitials() {
    if (name == null || name!.trim().isEmpty) return 'U';
    final parts = name!.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final diameter = radius * 2;
    final initials = _getInitials();

    final fallbackInitials = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.primaryLight,
        shape: BoxShape.circle,
        border: border,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: textStyle ??
            AppTypography.titleMedium.copyWith(
              color: textColor ?? colors.primary,
              fontWeight: FontWeight.w700,
              fontSize: radius * 0.8,
            ),
      ),
    );

    Widget avatarContent = ClipOval(
      child: AppNetworkImage(
        imageUrl: imageUrl,
        width: diameter,
        height: diameter,
        fit: BoxFit.cover,
        borderRadius: radius,
        placeholder: fallbackInitials,
        errorWidget: fallbackInitials,
      ),
    );

    if (border != null) {
      avatarContent = Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: border,
        ),
        child: avatarContent,
      );
    }

    if (badge != null) {
      avatarContent = Stack(
        clipBehavior: Clip.none,
        children: [
          avatarContent,
          Positioned(
            bottom: 0,
            right: 0,
            child: badge!,
          ),
        ],
      );
    }

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatarContent,
      );
    }

    return avatarContent;
  }
}

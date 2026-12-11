import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:prop_crm/core/constants/api_constants.dart';
import 'package:prop_crm/core/utilities/extensions.dart';
import 'app_loading_indicator.dart';

class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final IconData fallbackIcon;
  final Color? backgroundColor;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 12.0,
    this.fallbackIcon = Icons.spa_rounded,
    this.backgroundColor,
    this.placeholder,
    this.errorWidget,
  });

  /// Safely resolves and returns an [ImageProvider] for use with [CircleAvatar]
  /// or [DecorationImage].
  static ImageProvider? provider(String? rawUrl) {
    final resolved = ApiConstants.resolveImageUrl(rawUrl);
    if (resolved == null || resolved.isEmpty) return null;

    if (resolved.startsWith('data:image')) {
      try {
        final commaIdx = resolved.indexOf(',');
        final base64Str = commaIdx != -1
            ? resolved.substring(commaIdx + 1)
            : resolved;
        final bytes = base64Decode(base64Str.trim());
        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }

    if (resolved.startsWith('assets/')) {
      return AssetImage(resolved);
    }

    if (resolved.startsWith('http://') || resolved.startsWith('https://')) {
      return NetworkImage(resolved);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedUrl = ApiConstants.resolveImageUrl(imageUrl);

    Widget defaultFallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.primaryLight,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: (height != null && height! < 50) ? 20 : 28,
          color: colors.primary.withValues(alpha: 0.6),
        ),
      ),
    );

    Widget effectiveError = errorWidget ?? defaultFallback;

    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return placeholder ?? effectiveError;
    }

    // 1. Data URI (Base64 encoded image)
    if (resolvedUrl.startsWith('data:image')) {
      try {
        final commaIdx = resolvedUrl.indexOf(',');
        final base64Str = commaIdx != -1
            ? resolvedUrl.substring(commaIdx + 1)
            : resolvedUrl;
        final Uint8List bytes = base64Decode(base64Str.trim());
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => effectiveError,
          ),
        );
      } catch (_) {
        return effectiveError;
      }
    }

    // 2. Local Asset
    if (resolvedUrl.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          resolvedUrl,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => effectiveError,
        ),
      );
    }

    // 3. Remote Network Image (HTTP / HTTPS)
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        resolvedUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return placeholder ??
              AppSkeleton(
                width: width,
                height: height ?? 80,
                borderRadius: borderRadius,
              );
        },
        errorBuilder: (context, error, stackTrace) {
          return effectiveError;
        },
      ),
    );
  }
}

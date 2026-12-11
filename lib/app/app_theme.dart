import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_typography.dart';
import '../features/branches/data/models/branch_theme_model.dart';

/// ThemeExtension holding all branch-adaptive color tokens while keeping
/// semantic status colors consistent across branches.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color primaryMuted;

  final Color secondary;
  final Color secondaryLight;
  final Color secondaryDark;

  final Color accent;

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceDark;

  final Color border;
  final Color borderSubtle;
  final Color borderStrong;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textInverse;
  final Color textMuted;

  final Color onPrimary;
  final Color onSecondary;

  final Color success;
  final Color successLight;
  final Color warning;
  final Color warningLight;
  final Color error;
  final Color errorLight;
  final Color info;
  final Color infoLight;

  final Color shadow;
  final Color shadowMedium;

  const AppColorsExtension({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.primaryMuted,
    required this.secondary,
    required this.secondaryLight,
    required this.secondaryDark,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceDark,
    required this.border,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.textMuted,
    required this.onPrimary,
    required this.onSecondary,
    required this.success,
    required this.successLight,
    required this.warning,
    required this.warningLight,
    required this.error,
    required this.errorLight,
    required this.info,
    required this.infoLight,
    required this.shadow,
    required this.shadowMedium,
  });

  static const AppColorsExtension lightDefault = AppColorsExtension(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primaryLight: AppColors.primaryLight,
    primaryMuted: AppColors.primaryMuted,
    secondary: AppColors.secondary,
    secondaryLight: AppColors.secondaryLight,
    secondaryDark: AppColors.secondaryDark,
    accent: AppColors.secondary,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceMuted: AppColors.surfaceMuted,
    surfaceDark: AppColors.surfaceDark,
    border: AppColors.border,
    borderSubtle: AppColors.borderSubtle,
    borderStrong: AppColors.borderStrong,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textTertiary: AppColors.textTertiary,
    textInverse: AppColors.textInverse,
    textMuted: AppColors.textMuted,
    onPrimary: AppColors.textInverse,
    onSecondary: AppColors.textInverse,
    success: AppColors.success,
    successLight: AppColors.successLight,
    warning: AppColors.warning,
    warningLight: AppColors.warningLight,
    error: AppColors.error,
    errorLight: AppColors.errorLight,
    info: AppColors.info,
    infoLight: AppColors.infoLight,
    shadow: AppColors.shadow,
    shadowMedium: AppColors.shadowMedium,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? primaryMuted,
    Color? secondary,
    Color? secondaryLight,
    Color? secondaryDark,
    Color? accent,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceDark,
    Color? border,
    Color? borderSubtle,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textInverse,
    Color? textMuted,
    Color? onPrimary,
    Color? onSecondary,
    Color? success,
    Color? successLight,
    Color? warning,
    Color? warningLight,
    Color? error,
    Color? errorLight,
    Color? info,
    Color? infoLight,
    Color? shadow,
    Color? shadowMedium,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryMuted: primaryMuted ?? this.primaryMuted,
      secondary: secondary ?? this.secondary,
      secondaryLight: secondaryLight ?? this.secondaryLight,
      secondaryDark: secondaryDark ?? this.secondaryDark,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceDark: surfaceDark ?? this.surfaceDark,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textInverse: textInverse ?? this.textInverse,
      textMuted: textMuted ?? this.textMuted,
      onPrimary: onPrimary ?? this.onPrimary,
      onSecondary: onSecondary ?? this.onSecondary,
      success: success ?? this.success,
      successLight: successLight ?? this.successLight,
      warning: warning ?? this.warning,
      warningLight: warningLight ?? this.warningLight,
      error: error ?? this.error,
      errorLight: errorLight ?? this.errorLight,
      info: info ?? this.info,
      infoLight: infoLight ?? this.infoLight,
      shadow: shadow ?? this.shadow,
      shadowMedium: shadowMedium ?? this.shadowMedium,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t) ?? primaryDark,
      primaryLight:
          Color.lerp(primaryLight, other.primaryLight, t) ?? primaryLight,
      primaryMuted:
          Color.lerp(primaryMuted, other.primaryMuted, t) ?? primaryMuted,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      secondaryLight:
          Color.lerp(secondaryLight, other.secondaryLight, t) ?? secondaryLight,
      secondaryDark:
          Color.lerp(secondaryDark, other.secondaryDark, t) ?? secondaryDark,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceMuted:
          Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      surfaceDark: Color.lerp(surfaceDark, other.surfaceDark, t) ?? surfaceDark,
      border: Color.lerp(border, other.border, t) ?? border,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      borderStrong:
          Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textTertiary:
          Color.lerp(textTertiary, other.textTertiary, t) ?? textTertiary,
      textInverse: Color.lerp(textInverse, other.textInverse, t) ?? textInverse,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t) ?? onSecondary,
      success: Color.lerp(success, other.success, t) ?? success,
      successLight:
          Color.lerp(successLight, other.successLight, t) ?? successLight,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningLight:
          Color.lerp(warningLight, other.warningLight, t) ?? warningLight,
      error: Color.lerp(error, other.error, t) ?? error,
      errorLight: Color.lerp(errorLight, other.errorLight, t) ?? errorLight,
      info: Color.lerp(info, other.info, t) ?? info,
      infoLight: Color.lerp(infoLight, other.infoLight, t) ?? infoLight,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      shadowMedium:
          Color.lerp(shadowMedium, other.shadowMedium, t) ?? shadowMedium,
    );
  }
}

abstract class AppTheme {
  static ThemeData get lightTheme =>
      _buildThemeData(AppColorsExtension.lightDefault, Brightness.light);

  /// Safely parses a hex color string (e.g. `#8C6D46`, `8C6D46`, `0xFF8C6D46`).
  /// Returns `null` if the input is null, empty, or malformed.
  static Color? tryParseColor(String? hex) {
    if (hex == null) return null;
    var cleaned = hex.trim();
    if (cleaned.isEmpty) return null;

    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.toLowerCase().startsWith('0x')) {
      cleaned = cleaned.substring(2);
    }

    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    } else if (cleaned.length != 8) {
      return null;
    }

    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return null;
    return Color(value);
  }

  /// Generates a complete [ThemeData] from a [BranchThemeModel], falling back
  /// gracefully to [lightTheme] whenever theme data is null or invalid.
  static ThemeData fromBranchTheme(BranchThemeModel? branchTheme) {
    if (branchTheme == null) return lightTheme;

    final isDark = branchTheme.isDark;
    final parsedPrimary = tryParseColor(branchTheme.primaryColor);
    final parsedSecondary = tryParseColor(branchTheme.secondaryColor);
    final parsedAccent = tryParseColor(branchTheme.accentColor);
    final parsedScaffoldBg = tryParseColor(branchTheme.scaffoldBg);
    final parsedCardBg = tryParseColor(branchTheme.cardBg);

    // If no valid colors were provided and it's not dark mode, use default.
    if (!isDark &&
        parsedPrimary == null &&
        parsedSecondary == null &&
        parsedAccent == null &&
        parsedScaffoldBg == null &&
        parsedCardBg == null) {
      return lightTheme;
    }

    final primary =
        parsedPrimary ??
        (isDark ? const Color(0xFFD48A4C) : AppColors.primary);
    final secondary =
        parsedSecondary ??
        (isDark ? const Color(0xFFE6A870) : AppColors.secondary);
    final accent = parsedAccent ?? secondary;
    final background =
        parsedScaffoldBg ??
        (isDark ? const Color(0xFF121212) : AppColors.background);
    final surface =
        parsedCardBg ??
        (isDark ? const Color(0xFF1E1E1E) : AppColors.surface);

    final onPrimary =
        ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF1C1917);
    final onSecondary =
        ThemeData.estimateBrightnessForColor(secondary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF1C1917);

    final primaryLight = Color.lerp(
      primary,
      isDark ? surface : Colors.white,
      isDark ? 0.78 : 0.90,
    )!;
    final primaryMuted = Color.lerp(
      primary,
      isDark ? surface : Colors.white,
      0.55,
    )!;
    final primaryDark = Color.lerp(primary, Colors.black, 0.35)!;

    final secondaryLight = Color.lerp(
      secondary,
      isDark ? surface : Colors.white,
      isDark ? 0.78 : 0.88,
    )!;
    final secondaryDark = Color.lerp(secondary, Colors.black, 0.30)!;

    final surfaceMuted = isDark
        ? Color.lerp(surface, Colors.white, 0.08)!
        : Color.lerp(surface, background, 0.65)!;
    final surfaceDark = isDark ? background : AppColors.surfaceDark;

    final border = isDark
        ? Color.lerp(surface, Colors.white, 0.14)!
        : Color.lerp(surface, Colors.black, 0.10)!;
    final borderSubtle = isDark
        ? Color.lerp(surface, Colors.white, 0.08)!
        : Color.lerp(surface, Colors.black, 0.05)!;
    final borderStrong = isDark
        ? Color.lerp(surface, Colors.white, 0.24)!
        : Color.lerp(surface, Colors.black, 0.18)!;

    final textPrimary = isDark
        ? const Color(0xFFF5F5F4)
        : AppColors.textPrimary;
    final textSecondary = isDark
        ? const Color(0xFFD6D3D1)
        : AppColors.textSecondary;
    final textTertiary = isDark
        ? const Color(0xFFA8A29E)
        : AppColors.textTertiary;
    final textMuted = isDark ? const Color(0xFFA8A29E) : AppColors.textMuted;
    final textInverse = isDark ? const Color(0xFF1C1917) : Colors.white;

    final successLight = isDark
        ? Color.lerp(AppColors.success, surface, 0.78)!
        : AppColors.successLight;
    final warningLight = isDark
        ? Color.lerp(AppColors.warning, surface, 0.78)!
        : AppColors.warningLight;
    final errorLight = isDark
        ? Color.lerp(AppColors.error, surface, 0.78)!
        : AppColors.errorLight;
    final infoLight = isDark
        ? Color.lerp(AppColors.info, surface, 0.78)!
        : AppColors.infoLight;

    final shadow = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : AppColors.shadow;
    final shadowMedium = isDark
        ? Colors.black.withValues(alpha: 0.50)
        : AppColors.shadowMedium;

    final colors = AppColorsExtension(
      primary: primary,
      primaryDark: primaryDark,
      primaryLight: primaryLight,
      primaryMuted: primaryMuted,
      secondary: secondary,
      secondaryLight: secondaryLight,
      secondaryDark: secondaryDark,
      accent: accent,
      background: background,
      surface: surface,
      surfaceMuted: surfaceMuted,
      surfaceDark: surfaceDark,
      border: border,
      borderSubtle: borderSubtle,
      borderStrong: borderStrong,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      textInverse: textInverse,
      textMuted: textMuted,
      onPrimary: onPrimary,
      onSecondary: onSecondary,
      success: AppColors.success,
      successLight: successLight,
      warning: AppColors.warning,
      warningLight: warningLight,
      error: AppColors.error,
      errorLight: errorLight,
      info: AppColors.info,
      infoLight: infoLight,
      shadow: shadow,
      shadowMedium: shadowMedium,
    );

    return _buildThemeData(
      colors,
      isDark ? Brightness.dark : Brightness.light,
    );
  }

  static ThemeData _buildThemeData(
    AppColorsExtension colors,
    Brightness brightness,
  ) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      tertiary: colors.accent,
      onTertiary: colors.onSecondary,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerHighest: colors.surfaceMuted,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.border,
      outlineVariant: colors.borderSubtle,
      error: colors.error,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: colors.primary,
      scaffoldBackgroundColor: colors.background,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: AppTypography.bodyMedium.copyWith(color: colors.textTertiary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.error, width: 1.8),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.surface,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: colors.textPrimary,
        ),
        displayMedium: AppTypography.displayMedium.copyWith(
          color: colors.textPrimary,
        ),
        titleLarge: AppTypography.titleLarge.copyWith(
          color: colors.textPrimary,
        ),
        titleMedium: AppTypography.titleMedium.copyWith(
          color: colors.textPrimary,
        ),
        titleSmall: AppTypography.titleSmall.copyWith(
          color: colors.textPrimary,
        ),
        bodyLarge: AppTypography.bodyLarge.copyWith(color: colors.textPrimary),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: colors.textSecondary,
        ),
        bodySmall: AppTypography.bodySmall.copyWith(color: colors.textTertiary),
        labelLarge: AppTypography.labelLarge.copyWith(
          color: colors.textSecondary,
        ),
        labelSmall: AppTypography.labelSmall.copyWith(
          color: colors.textTertiary,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }
}

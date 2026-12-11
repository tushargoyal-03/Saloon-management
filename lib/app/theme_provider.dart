import 'package:flutter/material.dart';
import '../features/branches/data/models/branch_model.dart';
import '../features/branches/data/models/branch_theme_model.dart';
import 'app_theme.dart';

/// Centralized theme state that converts the selected branch's
/// [BranchThemeModel] into a [ThemeData] and notifies the root [MaterialApp].
class ThemeProvider extends ChangeNotifier {
  BranchThemeModel? _activeBranchTheme;
  ThemeData _themeData;

  ThemeProvider({BranchThemeModel? initialTheme})
    : _activeBranchTheme = initialTheme,
      _themeData = AppTheme.fromBranchTheme(initialTheme);

  ThemeData get themeData => _themeData;
  BranchThemeModel? get activeBranchTheme => _activeBranchTheme;

  /// Updates the active theme from a selected [BranchModel].
  /// No-ops if the branch theme configuration has not changed.
  void updateFromBranch(BranchModel? branch) {
    applyBranchTheme(branch?.theme);
  }

  /// Applies a [BranchThemeModel] directly, falling back to [AppTheme.lightTheme]
  /// when [branchTheme] is null or invalid.
  void applyBranchTheme(BranchThemeModel? branchTheme) {
    if (_activeBranchTheme == branchTheme) return;

    _activeBranchTheme = branchTheme;
    _themeData = AppTheme.fromBranchTheme(branchTheme);
    notifyListeners();
  }

  /// Resets the application theme back to the default light theme.
  void resetToDefault() {
    applyBranchTheme(null);
  }
}

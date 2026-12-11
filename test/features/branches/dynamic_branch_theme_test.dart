import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prop_crm/app/app_theme.dart';
import 'package:prop_crm/app/theme_provider.dart';
import 'package:prop_crm/core/constants/app_colors.dart';
import 'package:prop_crm/core/storage/storage_service.dart';
import 'package:prop_crm/features/branches/data/models/branch_model.dart';
import 'package:prop_crm/features/branches/data/models/branch_theme_model.dart';
import 'package:prop_crm/features/branches/data/models/chair_availability_model.dart';
import 'package:prop_crm/features/branches/domain/repositories/branch_repository.dart';
import 'package:prop_crm/features/branches/presentation/providers/branch_provider.dart';
import 'package:provider/provider.dart';

class _InMemoryStorageService implements StorageService {
  final Map<String, Object> _store = {};

  @override
  Future<void> init() async {}

  @override
  String? getString(String key) => _store[key] as String?;

  @override
  Future<bool> setString(String key, String value) async {
    _store[key] = value;
    return true;
  }

  @override
  int? getInt(String key) => _store[key] as int?;

  @override
  Future<bool> setInt(String key, int value) async {
    _store[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _store[key] as bool?;

  @override
  Future<bool> setBool(String key, bool value) async {
    _store[key] = value;
    return true;
  }

  @override
  double? getDouble(String key) => _store[key] as double?;

  @override
  Future<bool> setDouble(String key, double value) async {
    _store[key] = value;
    return true;
  }

  @override
  List<String>? getStringList(String key) => _store[key] as List<String>?;

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _store[key] = value;
    return true;
  }

  @override
  bool containsKey(String key) => _store.containsKey(key);

  @override
  Future<bool> remove(String key) async {
    _store.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _store.clear();
    return true;
  }
}

class _FakeBranchRepository implements BranchRepository {
  List<BranchModel> branchesToReturn;

  _FakeBranchRepository(this.branchesToReturn);

  @override
  Future<List<BranchModel>> getBranches({
    double? lat,
    double? lng,
    double? radiusKm,
    String? city,
    String? search,
    bool activeOnly = false,
  }) async {
    return activeOnly
        ? branchesToReturn.where((b) => b.isActive).toList()
        : branchesToReturn;
  }

  @override
  Future<BranchModel> getBranchById(String id) async {
    return branchesToReturn.firstWhere((b) => b.id == id);
  }

  @override
  Future<ChairAvailabilityModel> getChairAvailability({
    required String branchId,
    required String date,
    required String timeSlot,
    int? duration,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('BranchThemeModel & BranchModel serialization', () {
    test('parses theme object from API JSON and roundtrips via toJson', () {
      final json = {
        '_id': '6ad332d4875bc9094f795e56',
        'name': 'Downtown Central Flagship',
        'code': 'BR-641',
        'city': 'Jaipur - 302001',
        'address': 'Patel Marg',
        'phone': '8233389440',
        'theme': {
          'key': 'emerald_spa',
          'name': 'Emerald Spa',
          'primaryColor': '#10B981',
          'secondaryColor': '#34D399',
          'accentColor': '#059669',
          'scaffoldBg': '#061E18',
          'cardBg': '#0A2E25',
          'isDark': true,
        },
      };

      final branch = BranchModel.fromJson(json);
      expect(branch.theme, isNotNull);
      expect(branch.theme!.key, 'emerald_spa');
      expect(branch.theme!.name, 'Emerald Spa');
      expect(branch.theme!.primaryColor, '#10B981');
      expect(branch.theme!.secondaryColor, '#34D399');
      expect(branch.theme!.accentColor, '#059669');
      expect(branch.theme!.scaffoldBg, '#061E18');
      expect(branch.theme!.cardBg, '#0A2E25');
      expect(branch.theme!.isDark, isTrue);

      final roundtrip = BranchModel.fromJson(branch.toJson());
      expect(roundtrip.theme, equals(branch.theme));
    });

    test('handles missing or null theme gracefully', () {
      final branch = BranchModel.fromJson({
        '_id': 'b1',
        'name': 'No Theme Branch',
        'address': '123 Main',
        'phone': '9999999999',
      });

      expect(branch.theme, isNull);
      expect(branch.toJson().containsKey('theme'), isFalse);
    });
  });

  group('AppTheme hex parsing & ThemeData generation', () {
    test('tryParseColor handles valid and invalid hex formats safely', () {
      expect(AppTheme.tryParseColor('#8C6D46'), const Color(0xFF8C6D46));
      expect(AppTheme.tryParseColor('10b981'), const Color(0xFF10B981));
      expect(AppTheme.tryParseColor('0xFFBE4B6A'), const Color(0xFFBE4B6A));
      expect(AppTheme.tryParseColor(null), isNull);
      expect(AppTheme.tryParseColor(''), isNull);
      expect(AppTheme.tryParseColor('not-a-color'), isNull);
      expect(AppTheme.tryParseColor('#12345'), isNull);
    });

    testWidgets('fromBranchTheme falls back to default lightTheme on null or invalid', (tester) async {
      final fromNull = AppTheme.fromBranchTheme(null);
      expect(fromNull.primaryColor, AppColors.primary);
      expect(fromNull.scaffoldBackgroundColor, AppColors.background);

      final fromInvalid = AppTheme.fromBranchTheme(
        const BranchThemeModel(
          primaryColor: 'invalid',
          secondaryColor: '???',
          scaffoldBg: '',
          cardBg: null,
          isDark: false,
        ),
      );
      expect(fromInvalid.primaryColor, AppColors.primary);
      expect(fromInvalid.scaffoldBackgroundColor, AppColors.background);
      await tester.pumpAndSettle();
    });

    testWidgets('fromBranchTheme generates dark ThemeData when isDark is true', (tester) async {
      const darkBranchTheme = BranchThemeModel(
        key: 'royal_amethyst',
        name: 'Royal Amethyst',
        primaryColor: '#A855F7',
        secondaryColor: '#C084FC',
        accentColor: '#9333EA',
        scaffoldBg: '#150D21',
        cardBg: '#211433',
        isDark: true,
      );

      final theme = AppTheme.fromBranchTheme(darkBranchTheme);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, const Color(0xFFA855F7));
      expect(theme.colorScheme.secondary, const Color(0xFFC084FC));
      expect(theme.scaffoldBackgroundColor, const Color(0xFF150D21));
      expect(theme.cardTheme.color, const Color(0xFF211433));

      final ext = theme.extension<AppColorsExtension>();
      expect(ext, isNotNull);
      expect(ext!.primary, const Color(0xFFA855F7));
      expect(ext.background, const Color(0xFF150D21));
      expect(ext.surface, const Color(0xFF211433));
      // Semantic colors remain unchanged
      expect(ext.error, AppColors.error);
      expect(ext.success, AppColors.success);
      await tester.pumpAndSettle();
    });
  });

  group('BranchProvider persistence & dynamic MaterialApp theme switching', () {
    const branchA = BranchModel(
      id: 'branch_a',
      name: 'Branch A',
      address: 'Addr A',
      phone: '1111111111',
      theme: BranchThemeModel(
        key: 'champagne_ivory',
        primaryColor: '#8C6D46',
        secondaryColor: '#B3936B',
        scaffoldBg: '#FDFBF7',
        cardBg: '#FFFFFF',
        isDark: false,
      ),
    );

    const branchB = BranchModel(
      id: 'branch_b',
      name: 'Branch B',
      address: 'Addr B',
      phone: '2222222222',
      theme: BranchThemeModel(
        key: 'emerald_spa',
        primaryColor: '#10B981',
        secondaryColor: '#34D399',
        scaffoldBg: '#061E18',
        cardBg: '#0A2E25',
        isDark: true,
      ),
    );

    const branchC = BranchModel(
      id: 'branch_c',
      name: 'Branch C',
      address: 'Addr C',
      phone: '3333333333',
      theme: BranchThemeModel(
        key: 'rose_quartz',
        primaryColor: '#BE4B6A',
        secondaryColor: '#FB7185',
        scaffoldBg: '#FFF5F7',
        cardBg: '#FFFFFF',
        isDark: false,
      ),
    );

    testWidgets('persists selected branch and restores its theme on restart', (tester) async {
      final storage = _InMemoryStorageService();
      final repo = _FakeBranchRepository([branchA, branchB]);

      final provider1 = BranchProvider(repository: repo, storageService: storage);
      expect(provider1.selectedBranch, isNull);

      final saved = await provider1.selectBranch(branchB);
      expect(saved, isTrue);

      // Simulate app restart with a fresh BranchProvider + ThemeProvider
      final provider2 = BranchProvider(repository: repo, storageService: storage);
      expect(provider2.selectedBranch?.id, 'branch_b');
      expect(provider2.selectedBranch?.theme?.key, 'emerald_spa');

      final themeProvider = ThemeProvider(
        initialTheme: provider2.selectedBranch?.theme,
      );
      expect(themeProvider.themeData.brightness, Brightness.dark);
      expect(
        themeProvider.themeData.colorScheme.primary,
        const Color(0xFF10B981),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('MaterialApp updates ThemeData immediately on branch switch', (
      tester,
    ) async {
      final storage = _InMemoryStorageService();
      final repo = _FakeBranchRepository([branchA, branchB, branchC]);
      final branchProvider = BranchProvider(
        repository: repo,
        storageService: storage,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BranchProvider>.value(value: branchProvider),
            ChangeNotifierProxyProvider<BranchProvider, ThemeProvider>(
              create: (ctx) => ThemeProvider(
                initialTheme: ctx.read<BranchProvider>().selectedBranch?.theme,
              ),
              update: (_, bp, tp) {
                final provider = tp ?? ThemeProvider();
                provider.updateFromBranch(bp.selectedBranch);
                return provider;
              },
            ),
          ],
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return MaterialApp(
                theme: themeProvider.themeData,
                home: Builder(
                  builder: (ctx) => Scaffold(
                    body: Text(
                      'Primary',
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      // Initially default theme
      var scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
        AppColors.primary,
      );

      // Select Branch A
      await branchProvider.selectBranch(branchA);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
        const Color(0xFF8C6D46),
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        const Color(0xFFFDFBF7),
      );

      // Select Branch B (dark)
      await branchProvider.selectBranch(branchB);
      await tester.pumpAndSettle();
      scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold, isNotNull);
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
        const Color(0xFF10B981),
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.dark,
      );

      // Select Branch C
      await branchProvider.selectBranch(branchC);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).colorScheme.primary,
        const Color(0xFFBE4B6A),
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        Brightness.light,
      );
    });
  });
}

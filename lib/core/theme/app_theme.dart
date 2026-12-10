import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';

import '../auth/college.dart';
import 'brand_colors.dart';

/// The light theme the web mobile app uses, accented with the application colour.
ThemeData buildAppTheme(Color appColor) {
  final scheme = ColorScheme.fromSeed(
    seedColor: appColor,
    primary: appColor,
    onPrimary: Colors.white,
    surface: BrandColors.card,
    onSurface: BrandColors.ink,
    error: BrandColors.danger,
  ).copyWith(outline: BrandColors.line, outlineVariant: BrandColors.raised, onSurfaceVariant: BrandColors.textDim);

  final rounded = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: BrandColors.page,
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: BrandColors.card,
      foregroundColor: BrandColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      shadowColor: BrandColors.line,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      titleTextStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: BrandColors.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: BrandColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rounded.copyWith(side: const BorderSide(color: BrandColors.line)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: appColor,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: rounded,
        textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: appColor,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: appColor, width: 1.5),
        shape: rounded,
        textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: BrandColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BrandColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BrandColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: appColor, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: BrandColors.card,
      indicatorColor: appColor.withValues(alpha: 0.12),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? appColor : BrandColors.textDim),
      ),
    ),
    dividerTheme: const DividerThemeData(color: BrandColors.line, space: 1),
  );
}

/// The colour a student of [college] sees the app in: their college's, else the application colour.
Color collegeAppColor(College? college, Color appColor) => switch (college) {
  College.ukbc => BrandColors.ukbcApp,
  College.fairfield => BrandColors.fsbApp,
  College.lsst || null => appColor,
};

import 'package:flutter/material.dart';

abstract final class RemateColors {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const brown = Color(0xFF603F26);
  static const tan = Color(0xFFC49A6C);
  static const peach = Color(0xFFFEDBB5);
  static const cream = Color(0xFFFFEAC5);
  static const powerOn = Color(0xFF2E9D5B);
  static const powerOff = Color(0xFFD64545);
}

const _fontFamily = 'PlusJakartaSans';

ThemeData buildRemateTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: RemateColors.brown,
        brightness: Brightness.light,
      ).copyWith(
        primary: RemateColors.brown,
        onPrimary: RemateColors.white,
        secondary: RemateColors.tan,
        onSecondary: RemateColors.black,
        surface: RemateColors.white,
        onSurface: RemateColors.black,
        outline: RemateColors.tan,
        surfaceContainerHighest: RemateColors.cream,
        surfaceContainerHigh: RemateColors.peach,
        surfaceContainer: RemateColors.cream,
        surfaceContainerLow: RemateColors.cream,
        surfaceContainerLowest: RemateColors.white,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: RemateColors.white,
    visualDensity: VisualDensity.standard,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: RemateColors.white,
      foregroundColor: RemateColors.black,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: RemateColors.black,
      displayColor: RemateColors.brown,
    ),
    cardTheme: CardThemeData(
      color: RemateColors.cream,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: RemateColors.cream,
      hintStyle: const TextStyle(
        color: RemateColors.brown,
        fontFamily: _fontFamily,
      ),
      prefixIconColor: RemateColors.brown,
      suffixIconColor: RemateColors.brown,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: RemateColors.brown, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: RemateColors.brown,
        foregroundColor: RemateColors.white,
        disabledBackgroundColor: RemateColors.tan.withValues(alpha: 0.45),
        disabledForegroundColor: RemateColors.white.withValues(alpha: 0.8),
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: RemateColors.brown,
        disabledForegroundColor: RemateColors.tan,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: RemateColors.cream,
      selectedColor: RemateColors.brown,
      disabledColor: RemateColors.cream.withValues(alpha: 0.5),
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: RemateColors.black,
        fontFamily: _fontFamily,
      ),
      secondaryLabelStyle: const TextStyle(
        color: RemateColors.white,
        fontFamily: _fontFamily,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: RemateColors.white,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: RemateColors.white,
      showDragHandle: true,
      dragHandleColor: RemateColors.tan,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: RemateColors.cream, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: RemateColors.brown,
      contentTextStyle: const TextStyle(
        color: RemateColors.white,
        fontFamily: _fontFamily,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

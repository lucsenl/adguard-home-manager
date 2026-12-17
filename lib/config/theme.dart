import 'package:flutter/material.dart';
import 'package:adguard_home_manager/constants/adguard_green_color.dart';

// Semantic surfaces from AdGuard Home client_v2; retain user-selected accents.
ThemeData _theme(Brightness brightness, ColorScheme? custom, [Color? seed]) {
  final dark = brightness == Brightness.dark;
  final base = custom ?? ColorScheme.fromSeed(
    seedColor: seed ?? adguardGreenColor, brightness: brightness,
  );
  final page = Color(dark ? 0xff1f1f1f : 0xffffffff);
  final panel = Color(dark ? 0xff3d3d3d : 0xfff6f6f6);
  final ink = Color(dark ? 0xffe4e4e4 : 0xff3d3d3d);
  final muted = Color(dark ? 0xffd2d2d2 : 0xff5b5b5b);
  final border = Color(dark ? 0xff5b5b5b : 0xffd2d2d2);
  final scheme = base.copyWith(
    surface: page, onSurface: ink, onSurfaceVariant: muted,
    surfaceContainerLowest: page, surfaceContainerLow: panel,
    surfaceContainer: panel, surfaceContainerHigh: panel,
    surfaceContainerHighest: panel, outline: border, outlineVariant: border,
    surfaceTint: Colors.transparent,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  final outlined = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border),
  );
  final button = ButtonStyle(shape: WidgetStatePropertyAll(shape));
  return ThemeData(
    useMaterial3: true, brightness: brightness, colorScheme: scheme,
    scaffoldBackgroundColor: page, dividerColor: border,
    appBarTheme: AppBarTheme(backgroundColor: page, foregroundColor: ink,
      elevation: 0, scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent),
    cardTheme: CardThemeData(color: dark ? panel : page, elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: border))),
    dialogTheme: DialogThemeData(backgroundColor: page, shape: shape,
      surfaceTintColor: Colors.transparent),
    popupMenuTheme: PopupMenuThemeData(color: page, shape: shape,
      surfaceTintColor: Colors.transparent),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: page, shape: shape),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: panel,
      elevation: 0, indicatorShape: shape, surfaceTintColor: Colors.transparent),
    navigationRailTheme: NavigationRailThemeData(backgroundColor: panel,
      indicatorShape: shape),
    listTileTheme: ListTileThemeData(tileColor: Colors.transparent,
      textColor: muted, iconColor: muted, shape: shape),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: panel,
      border: outlined, enabledBorder: outlined,
      focusedBorder: outlined.copyWith(borderSide: BorderSide(color: scheme.primary, width: 2))),
    filledButtonTheme: FilledButtonThemeData(style: button),
    elevatedButtonTheme: ElevatedButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(style: button),
    textButtonTheme: TextButtonThemeData(style: button),
    floatingActionButtonTheme: FloatingActionButtonThemeData(shape: shape),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating,
      shape: shape, elevation: 4),
  );
}

ThemeData lightTheme(ColorScheme? dynamicColorScheme) =>
    _theme(Brightness.light, dynamicColorScheme);
ThemeData darkTheme(ColorScheme? dynamicColorScheme) =>
    _theme(Brightness.dark, dynamicColorScheme);
ThemeData lightThemeOldVersions(MaterialColor primaryColor) =>
    _theme(Brightness.light, null, primaryColor);
ThemeData darkThemeOldVersions(MaterialColor primaryColor) =>
    _theme(Brightness.dark, null, primaryColor);

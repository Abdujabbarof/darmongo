import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Ilova mavzusi. Shrift — Outfit (lotin), kirill harflari uchun Onest (W-01). Qorong‘i rejim yo‘q (APP_TZ §5).
ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: DG.primary,
    onPrimary: DG.ink,
    secondary: DG.primaryD,
    onSecondary: DG.white,
    error: DG.danger,
    onError: DG.white,
    surface: DG.white,
    onSurface: DG.ink,
    surfaceContainerHighest: DG.neutral,
    outline: DG.line2,
    outlineVariant: DG.line,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Outfit',
    fontFamilyFallback: const ['Onest'],
    scaffoldBackgroundColor: DG.white,
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: DG.ink, displayColor: DG.ink, fontFamily: 'Outfit', fontFamilyFallback: const ['Onest']),
    appBarTheme: const AppBarTheme(
      backgroundColor: DG.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: DG.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
    dividerTheme: const DividerThemeData(color: DG.line, thickness: 1, space: 1),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DG.white,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Color(0x730F2A33), // siyoh, 45% (I08)
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      showDragHandle: false,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DG.ink,
      contentTextStyle: const TextStyle(color: DG.white, fontSize: 14, fontFamily: 'Outfit', fontFamilyFallback: ['Onest']),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DG.white,
      hintStyle: const TextStyle(color: DG.ink3, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.line2)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.line2)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.primaryD, width: 1.4)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.danger)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.danger, width: 1.4)),
      errorStyle: const TextStyle(color: DG.danger, fontSize: 13),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? DG.primary : DG.white),
      checkColor: const WidgetStatePropertyAll(DG.ink),
      side: const BorderSide(color: DG.line2, width: 1.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? DG.primary : DG.line2),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: DG.primary, linearTrackColor: DG.line, circularTrackColor: Colors.transparent),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: DG.primaryD, selectionHandleColor: DG.primaryD),
  );
}

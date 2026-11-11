import 'package:flutter/material.dart';

/// Brend tokenlari — docs/BREND_TOKENLARI.md va web/app/globals.css (@theme) bilan bir xil.
abstract final class DG {
  static const primary = Color(0xFF4DD0E1);
  static const primaryD = Color(0xFF00838F);
  static const secondary = Color(0xFF80DEEA);
  static const tint = Color(0xFFB2EBF2);
  static const soft = Color(0xFFE0F7FA);
  static const neutral = Color(0xFFF1F6F7);
  static const ink = Color(0xFF0F2A33);
  static const ink2 = Color(0xFF52666D);
  static const ink3 = Color(0xFF8FA1A7);
  static const line = Color(0xFFE3ECEE);
  static const line2 = Color(0xFFCFDDE0);
  static const white = Color(0xFFFFFFFF);
  static const danger = Color(0xFFD64545);
  static const dangerT = Color(0xFFFDEEEE);
  static const img = Color(0xFFEAF1F3);
  static const map = Color(0xFFE9F2F4);

  /// Mobil chet (design/source/core.py — BPS["mobile"]["M"]).
  static const pad = 16.0;

  /// Banner gradienti (secondary → tint).
  static const bannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary, tint],
  );

  // Harf oralig‘i (BREND_TOKENLARI: sarlavha −2,4%, bo‘lim −1,4%, izoh +2%) — em → px shrift o‘lchamiga ko‘paytiriladi.
  static double title(double size) => size * -0.024;
  static double section(double size) => size * -0.014;
}

/// Matn uslublari: o‘lchamlar design/source/screens_app.py va sayt mobil freymlaridan.
abstract final class DGText {
  static TextStyle pageTitle([double size = 24]) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: DG.title(size), color: DG.ink, height: 1.2);
  static TextStyle sheetTitle([double size = 22]) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w800, letterSpacing: DG.title(size), color: DG.ink, height: 28 / 22);
  static TextStyle section([double size = 20]) =>
      TextStyle(fontSize: size, fontWeight: FontWeight.w600, letterSpacing: DG.section(size), color: DG.ink, height: 1.3);
  static const body = TextStyle(fontSize: 15, color: DG.ink, height: 1.35);
  static const bodyMuted = TextStyle(fontSize: 15, color: DG.ink2, height: 24 / 15);
  static const small = TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13);
  static const caption = TextStyle(fontSize: 12, color: DG.ink3, height: 16 / 12);
  static const groupLabel = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink3);
}

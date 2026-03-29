import 'package:flutter/material.dart';

class SEColors {
  SEColors._();

  // ── Core backgrounds ─────────────────────────────────────────────────────────
  static const background = Color(0xFF0C0C14); // near-black, blue undertone
  static const surfaceDeep = Color(0xFF12121E); // card bg on dark
  static const surface = Color(0xFF1A1A2E); // elevated card
  static const surfaceOverlay = Color(0xFF1F1F32); // modal / sheet bg
  static const surfaceLight = Color(0xFFF4F3FB); // light mode bg
  static const surfaceWhite = Color(0xFFFFFFFF);

  // ── Brand ────────────────────────────────────────────────────────────────────
  static const primary = Color(0xFF6C63FF); // electric violet
  static const primaryLight = Color(0xFF8F88FF);
  static const primaryDark = Color(0xFF4B44C8);
  static const primaryMuted = Color(0xFF2E2A7A); // for faint bg tints

  static const accent = Color(0xFFE8FF57); // acid lime — sharp contrast
  static const accentDark = Color(0xFFB8F046);

  // ── Text ─────────────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFFF0EFF8);
  static const textSecondary = Color(0xFF8A88A8);
  static const textMuted = Color(0xFF4E4D6A);
  static const textDark = Color(0xFF0F0E1A); // on light / accent surfaces
  static const textAccent = Color(0xFF6C63FF);

  // ── Semantic ─────────────────────────────────────────────────────────────────
  static const online = Color(0xFF22C55E);
  static const positive = Color(0xFF4ADE80); // success / green
  static const positiveDark = Color(0xFF16A34A);
  static const negative = Color(0xFFFF6B6B); // error / red
  static const negativeDark = Color(0xFFDC2626);
  static const warning = Color(0xFFFBBF24); // amber
  static const warningDark = Color(0xFFD97706);
  static const info = Color(0xFF38BDF8); // sky blue
  static const infoDark = Color(0xFF0284C7);

  // ── Category badge backgrounds ────────────────────────────────────────────────
  static const badgeTravel = Color(0xFF1E1B3A);
  static const badgeStay = Color(0xFF1A2130);
  static const badgeHousehold = Color(0xFF1E2A1E);
  static const badgeActivities = Color(0xFF2A1E2A);
  static const badgeSocial = Color(0xFF251E3A);
  static const badgeFood = Color(0xFF2A221A);
  static const badgeShopping = Color(0xFF1E2830);
  static const badgeOrange = Color(0xFF2A1E14);
  static const badgeOthers = Color(0xFF1E1E2A);

  // ── Dividers / borders ────────────────────────────────────────────────────────
  static const divider = Color(0xFF252538);
  static const greyLight = Color(0xFF2E2E48);
  static const inputBorder = Color(0xFF2A2A42);
  static const inputBorderFocus = Color(0xFF6C63FF);
  static const cardShadow = Color(0x40000000);
  static const cardShadowDeep = Color(0x60000000);
  static const cardShadowSoft = Color(0x1A6C63FF);

  // ── Gradients ─────────────────────────────────────────────────────────────────
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C63FF), Color(0xFF9B59D6)],
  );

  static const primaryGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF6C63FF), Color(0xFF4B44C8)],
  );

  /// Auth hero — near-black with subtle violet depth
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF08080F), Color(0xFF141428)],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8FF57), Color(0xFFB8F046)],
  );

  static const cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A2E), Color(0xFF141428)],
  );

  static const negativeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B6B), Color(0xFFEF4444)],
  );

  static const positiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
  );

  static const warningGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
  );

  // ── Category color helpers ────────────────────────────────────────────────────

  /// Returns the foreground (icon/text) colour for a category label.
  static Color categoryFg(String category) {
    switch (category.toUpperCase()) {
      case 'FOOD':
        return const Color(0xFFFF9F43);
      case 'TRAVEL':
        return const Color(0xFF54A0FF);
      case 'STAY':
        return const Color(0xFF48DBFB);
      case 'ACTIVITIES':
        return const Color(0xFFFF6B9D);
      case 'SHOPPING':
        return const Color(0xFF5F27CD);
      case 'OTHERS':
        return const Color(0xFFA29BFE);
      default:
        return primaryLight;
    }
  }

  /// Returns the background tint colour for a category label.
  static Color categoryBg(String category) {
    switch (category.toUpperCase()) {
      case 'FOOD':
        return badgeFood;
      case 'TRAVEL':
        return badgeTravel;
      case 'STAY':
        return badgeStay;
      case 'ACTIVITIES':
        return badgeActivities;
      case 'SHOPPING':
        return badgeShopping;
      case 'OTHERS':
        return badgeOthers;
      default:
        return surfaceDeep;
    }
  }

  /// Returns a LinearGradient tinted by category — useful for hero cards.
  static LinearGradient categoryGradient(String category) {
    final fg = categoryFg(category);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [fg.withValues(alpha: 0.12), fg.withValues(alpha: 0.04)],
    );
  }

  // ── Opacity helpers ───────────────────────────────────────────────────────────

  /// Primary at varying opacities — avoids calling withValues inline everywhere.
  static Color primaryOp(double opacity) => primary.withValues(alpha: opacity);

  static Color negativeOp(double opacity) =>
      negative.withValues(alpha: opacity);

  static Color positiveOp(double opacity) =>
      positive.withValues(alpha: opacity);

  static Color accentOp(double opacity) => accent.withValues(alpha: opacity);
}

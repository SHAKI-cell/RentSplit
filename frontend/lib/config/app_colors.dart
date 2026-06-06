// config/app_colors.dart
// Teal color scheme matching the RentSplit Proof brand.

import 'package:flutter/material.dart';

class AppColors {
  // ── Brand Teal ───────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF14B8A6);
  static const Color primaryLight = Color(0xFF5EEAD4);
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color accent = Color(0xFF2DD4BF);

  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color background = Color(0xFFF0FDFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE6FFFA);
  static const Color cardBg = Color(0xFFFFFFFF);

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMedium = Color(0xFF374151);
  static const Color textLight = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);

  // ── Utility ──────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color shadow = Color(0x1A000000);

  // ── Gradient ─────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Category chip colors ─────────────────────────────────────────────────
  static const Map<String, Color> categoryColors = {
    'electricity': Color(0xFFFEF3C7),
    'internet': Color(0xFFDBEAFE),
    'groceries': Color(0xFFDCFCE7),
    'gas': Color(0xFFFFEDD5),
    'maintenance': Color(0xFFF3E8FF),
    'water': Color(0xFFE0F2FE),
    'other': Color(0xFFF3F4F6),
  };

  static const Map<String, Color> categoryIconColors = {
    'electricity': Color(0xFFD97706),
    'internet': Color(0xFF2563EB),
    'groceries': Color(0xFF16A34A),
    'gas': Color(0xFFEA580C),
    'maintenance': Color(0xFF7C3AED),
    'water': Color(0xFF0284C7),
    'other': Color(0xFF6B7280),
  };
}


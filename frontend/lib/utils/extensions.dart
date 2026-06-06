// utils/extensions.dart – Handy Dart extensions

import 'package:intl/intl.dart';

extension CurrencyFormat on double {
  String toRupees() => '₹${NumberFormat('#,##,##0.00', 'en_IN').format(this)}';
  String toRupeesCompact() =>
      '₹${NumberFormat('#,##,##0', 'en_IN').format(this)}';
}

extension MonthFormat on String {
  /// Converts "2025-01" → "January 2025"
  String toMonthLabel() {
    try {
      final parts = split('-');
      final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('MMMM yyyy').format(dt);
    } catch (_) {
      return this;
    }
  }
}

extension CapitalizeFirst on String {
  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}


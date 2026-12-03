import 'package:intl/intl.dart';

class AppFormatters {
  const AppFormatters._();

  static final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  static String formatCurrency(double value) {
    return _currencyFormatter.format(value);
  }

  static String formatDateTimeForApi(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  /// Extracts a short 3-letter airport code if formatted like "... (BOG)"
  /// or falls back to the first 3 alphanumeric characters.
  static String airportCode(String airportName) {
    final trimmed = airportName.trim();
    if (trimmed.isEmpty) return '---';

    final parenMatch = RegExp(r'\(([A-Za-z]{3,4})\)').firstMatch(trimmed);
    if (parenMatch != null) {
      return parenMatch.group(1)!.toUpperCase();
    }

    final clean = trimmed.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (clean.isEmpty) return '---';
    final end = clean.length >= 3 ? 3 : clean.length;
    return clean.substring(0, end).toUpperCase();
  }
}

import 'package:intl/intl.dart';

/// Number and date formatting used across the app.
class Fmt {
  Fmt._();

  /// Change this to show another currency, e.g. '\$' or '€'.
  static const currency = 'Rs ';

  static final _money = NumberFormat('#,##0.##');
  static final _compact = NumberFormat.compact();

  static String money(double v) => '${v < 0 ? '-' : ''}$currency${_money.format(v.abs())}';

  static String signed(double v, {required bool income}) =>
      '${income ? '+' : '-'} $currency${_money.format(v.abs())}';

  static String compact(double v) => _compact.format(v);

  /// Amount for an input field: no grouping, no trailing ".0".
  static String plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  static String date(DateTime d) => DateFormat('dd MMM yyyy').format(d);
  static String dayHeader(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(d.year, d.month, d.day)).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEEE, dd MMM yyyy').format(d);
  }

  static String monthShort(DateTime d) => DateFormat('MMM').format(d);
  static String dayMonth(DateTime d) => DateFormat('dd MMM').format(d);
}

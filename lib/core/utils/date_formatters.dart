import 'package:intl/intl.dart';

class DateFormatters {
  DateFormatters._();

  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _shortDateTime = DateFormat('MMM d • h:mm a');
  static final DateFormat _timeOnly = DateFormat('h:mm a');

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String shortDateTime(DateTime date) => _shortDateTime.format(date);

  static String timeOnly(DateTime date) => _timeOnly.format(date);

  static String relativeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.isNegative) {
      final ahead = diff.abs();
      if (ahead.inMinutes < 60) return 'in ${ahead.inMinutes}m';
      if (ahead.inHours < 24) return 'in ${ahead.inHours}h';
      return 'in ${ahead.inDays}d';
    }
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String formatCountdown(Duration remaining) {
    final isOverdue = remaining.isNegative;
    final abs = remaining.abs();
    final hours = abs.inHours;
    final minutes = abs.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = abs.inSeconds.remainder(60).toString().padLeft(2, '0');
    final formatted = hours > 0 ? '${hours}h ${minutes}m' : '$minutes:$seconds';
    return isOverdue ? 'OVERDUE +$formatted' : '$formatted left';
  }
}

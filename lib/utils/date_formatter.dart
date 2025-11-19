import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  /// Format date as "15 Nov 2024"
  static String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  /// Format date as "15 November 2024"
  static String formatDateLong(DateTime date) {
    return DateFormat('d MMMM yyyy').format(date);
  }

  /// Format time as "14:30"
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  /// Format datetime as "15 Nov 2024, 14:30"
  static String formatDateTime(DateTime date) {
    return DateFormat('d MMM yyyy, HH:mm').format(date);
  }

  /// Format as "2 hours ago", "3 days ago"
  static String formatTimeAgo(DateTime date) {
    return timeago.format(date, locale: 'en_short');
  }

  /// Format for date picker
  static String formatForPicker(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Get day name (Monday, Tuesday, etc)
  static String getDayName(DateTime date) {
    return DateFormat('EEEE').format(date);
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  /// Get relative date string (Today, Yesterday, or formatted date)
  static String getRelativeDateString(DateTime date) {
    if (isToday(date)) {
      return 'Today';
    } else if (isYesterday(date)) {
      return 'Yesterday';
    } else {
      return formatDate(date);
    }
  }

  /// Format for section headers in timeline
  static String formatSectionHeader(DateTime date) {
    if (isToday(date)) {
      return 'Today, ${formatDate(date)}';
    } else if (isYesterday(date)) {
      return 'Yesterday, ${formatDate(date)}';
    } else {
      return '${getDayName(date)}, ${formatDate(date)}';
    }
  }

  static String formatDateOnly(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year;
  return '$day/$month/$year';
}
}
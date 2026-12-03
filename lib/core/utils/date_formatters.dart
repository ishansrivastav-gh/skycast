import 'package:intl/intl.dart';

class DateFormatters {
  DateFormatters._();

  static final DateFormat _hour = DateFormat('h a');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _weekday = DateFormat('EEE');
  static final DateFormat _dayMonth = DateFormat('d MMM');

  static String hour(DateTime t) => _hour.format(t);
  static String time(DateTime t) => _time.format(t);
  static String dayMonth(DateTime t) => _dayMonth.format(t);

  /// "Today", "Tomorrow" or a short weekday, relative to [today].
  static String dayLabel(DateTime day, DateTime today) {
    final d = DateTime(day.year, day.month, day.day);
    final t = DateTime(today.year, today.month, today.day);
    final diff = d.difference(t).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return _weekday.format(day);
  }

  /// "just now", "5 min ago", "2 h ago", "3 d ago".
  static String relative(DateTime then, DateTime now) {
    final diff = now.difference(then);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }
}

import 'package:intl/intl.dart';

class AppDateUtils {
  static String full(DateTime date) => DateFormat('MMM d, yyyy').format(date);
  static String withTime(DateTime date) =>
      DateFormat('MMM d, yyyy • h:mm a').format(date);
  static String greeting(DateTime now) {
    if (now.hour < 12) return 'Good morning';
    if (now.hour < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

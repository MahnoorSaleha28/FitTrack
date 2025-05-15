// extends DateTime to get formatted dates/times (for history)
extension DateExtension on DateTime {
  DateTime getDateOnly() {
    return DateTime(year, month, day);
  }
}
part of 'extensions.dart';

extension DateTimeExtensions on DateTime {
  /// Formats the DateTime to a readable string format.
  /// Example: "July 3, 2024 10:30 AM"
  String toReadableString() {
    DateFormat formatter = DateFormat("MMMM d, yyyy hh:mm a");
    return formatter.format(this);
  }

  /// Formats the DateTime to a date-only string format.
  /// Example: "July 3, 2024"
  String toDateString() {
    DateFormat formatter = DateFormat("MMMM d, yyyy");
    return formatter.format(this);
  }

  String toDateString2() {
    DateFormat formatter = DateFormat("dd, MMMM yyyy");
    return formatter.format(this);
  }

  /// Formats the DateTime to a time-only string format with AM/PM notation.
  /// Example: "10:30 AM"
  String toTimeString() {
    DateFormat formatter = DateFormat("hh:mm a");
    return formatter.format(this);
  }

  /// Formats the DateTime to a short date string format.
  /// Example: "07/03/2024"
  String toShortDateString() {
    DateFormat formatter = DateFormat("MM/dd/yyyy");
    return formatter.format(this);
  }

  /// Formats the DateTime to a short time string format in 24-hour notation.
  /// Example: "22:30"
  String toShortTimeString() {
    DateFormat formatter = DateFormat("HH:mm");
    return formatter.format(this);
  }

  /// Returns the DateTime as an ISO 8601 string.
  /// Example: "2024-07-03T22:30:00.000"
  String toIso8601String() {
    return this.toIso8601String();
  }

  /// Formats the DateTime to a string with the full name of the weekday.
  /// Example: "Wednesday"
  String toWeekdayString() {
    DateFormat formatter = DateFormat("EEEE");
    return formatter.format(this);
  }

  /// Formats the DateTime to a string with the month and year.
  /// Example: "July 2024"
  String toMonthYearString() {
    DateFormat formatter = DateFormat("MMMM yyyy");
    return formatter.format(this);
  }

  /// Formats the DateTime to a string with the day and month.
  /// Example: "3 July"
  String toDayMonthString() {
    DateFormat formatter = DateFormat("d MMMM");
    return formatter.format(this);
  }

  /// Formats the DateTime to a string in the "day.month.year" format.
  /// Example: "2.9.2024"
  String toDayMonthYearString() {
    DateFormat formatter = DateFormat("d.M.yyyy");
    return formatter.format(this);
  }
}

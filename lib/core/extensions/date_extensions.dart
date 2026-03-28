/// Date formatting extensions with French locale support.
library;

import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

extension DateTimeExtensions on DateTime {
  // ── Formatting ────────────────────────────────────────────────────────

  /// Format as "dd/MM/yyyy" (e.g., "28/03/2026").
  String get formatShort =>
      DateFormat(AppConstants.dateFormatShort, 'fr_FR').format(this);

  /// Format as "dd MMMM yyyy" (e.g., "28 mars 2026").
  String get formatLong =>
      DateFormat(AppConstants.dateFormatLong, 'fr_FR').format(this);

  /// Format as "EEEE dd MMMM yyyy" (e.g., "samedi 28 mars 2026").
  String get formatFull =>
      DateFormat(AppConstants.dateFormatFull, 'fr_FR').format(this);

  /// Format as ISO date "yyyy-MM-dd".
  String get formatISO =>
      DateFormat(AppConstants.dateFormatISO).format(this);

  /// Format as "dd/MM/yyyy HH:mm".
  String get formatDateTime =>
      DateFormat(AppConstants.dateTimeFormat, 'fr_FR').format(this);

  /// Format as "HH:mm".
  String get formatTime =>
      DateFormat(AppConstants.timeFormat).format(this);

  /// Format as "MMMM yyyy" (e.g., "mars 2026").
  String get formatMonthYear =>
      DateFormat(AppConstants.monthYearFormat, 'fr_FR').format(this);

  /// Format using a custom pattern.
  String format(String pattern, {String locale = 'fr_FR'}) =>
      DateFormat(pattern, locale).format(this);

  // ── Relative dates ────────────────────────────────────────────────────

  /// Return a human-readable relative date string in French.
  ///
  /// Examples: "aujourd'hui", "hier", "il y a 3 jours", "dans 2 jours",
  ///           "il y a 2 semaines", "il y a 3 mois", "15/06/2024"
  String get relative {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    final difference = date.difference(today).inDays;

    if (difference == 0) return "aujourd'hui";
    if (difference == -1) return 'hier';
    if (difference == 1) return 'demain';
    if (difference == -2) return 'avant-hier';
    if (difference == 2) return 'après-demain';

    if (difference > 0) {
      if (difference < 7) return 'dans $difference jours';
      if (difference < 14) return 'dans 1 semaine';
      if (difference < 30) return 'dans ${difference ~/ 7} semaines';
      if (difference < 60) return 'dans 1 mois';
      if (difference < 365) return 'dans ${difference ~/ 30} mois';
      return 'dans ${difference ~/ 365} an${difference ~/ 365 > 1 ? "s" : ""}';
    }

    final absDiff = difference.abs();
    if (absDiff < 7) return 'il y a $absDiff jours';
    if (absDiff < 14) return 'il y a 1 semaine';
    if (absDiff < 30) return 'il y a ${absDiff ~/ 7} semaines';
    if (absDiff < 60) return 'il y a 1 mois';
    if (absDiff < 365) return 'il y a ${absDiff ~/ 30} mois';
    if (absDiff < 730) return "il y a 1 an";
    return 'il y a ${absDiff ~/ 365} ans';
  }

  /// Return a short relative label useful for due dates.
  ///
  /// e.g., "En retard de 5 jours", "Due aujourd'hui", "Due dans 10 jours"
  String get dueDateLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(year, month, day);
    final difference = date.difference(today).inDays;

    if (difference == 0) return "Due aujourd'hui";
    if (difference > 0) return 'Due dans $difference jour${difference > 1 ? "s" : ""}';
    final overdue = difference.abs();
    return 'En retard de $overdue jour${overdue > 1 ? "s" : ""}';
  }

  // ── Utilities ─────────────────────────────────────────────────────────

  /// Start of the day (00:00:00).
  DateTime get startOfDay => DateTime(year, month, day);

  /// End of the day (23:59:59.999).
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// First day of the month.
  DateTime get startOfMonth => DateTime(year, month);

  /// Last day of the month.
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);

  /// First day of the year.
  DateTime get startOfYear => DateTime(year);

  /// Last day of the year.
  DateTime get endOfYear => DateTime(year, 12, 31, 23, 59, 59, 999);

  /// Whether this date is today.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Whether this date is in the past (before today).
  bool get isPast => isBefore(DateTime.now().startOfDay);

  /// Whether this date is in the future (after today).
  bool get isFuture => isAfter(DateTime.now().endOfDay);

  /// Whether this date falls within the current month.
  bool get isThisMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  /// Whether this date falls within the current year.
  bool get isThisYear => year == DateTime.now().year;

  /// Add business days (skipping weekends).
  DateTime addBusinessDays(int days) {
    var result = this;
    var remaining = days;
    while (remaining > 0) {
      result = result.add(const Duration(days: 1));
      if (result.weekday != DateTime.saturday &&
          result.weekday != DateTime.sunday) {
        remaining--;
      }
    }
    return result;
  }
}

extension NullableDateTimeExtensions on DateTime? {
  /// Format safely, returning a default string if null.
  String formatShortOrDefault([String defaultValue = '-']) =>
      this?.formatShort ?? defaultValue;

  /// Format safely, returning a default string if null.
  String formatLongOrDefault([String defaultValue = '-']) =>
      this?.formatLong ?? defaultValue;
}

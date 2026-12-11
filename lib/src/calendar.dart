/// Julian Day Number algorithms, calendar conversion, weekdays and clocks.
library;

import 'data.dart';
import 'types.dart';

/// Floor division (JavaScript `Math.floor(a / b)`) for a positive [b].
int _fdiv(int a, int b) => (a - a % b) ~/ b;

// ─── Julian Day Numbers ────────────────────────────────────────────

/// Julian Day Number of a Gregorian date.
int gregToJDN(int year, int month, int day) {
  final a = _fdiv(14 - month, 12);
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day +
      _fdiv(153 * m + 2, 5) +
      365 * y +
      _fdiv(y, 4) -
      _fdiv(y, 100) +
      _fdiv(y, 400) -
      32045;
}

/// Gregorian date of a Julian Day Number.
GregDate jdnToGreg(int jdn) {
  final a = jdn + 32044;
  final b = _fdiv(4 * a + 3, 146097);
  final c = a - _fdiv(146097 * b, 4);
  final d = _fdiv(4 * c + 3, 1461);
  final e = c - _fdiv(1461 * d, 4);
  final m = _fdiv(5 * e + 2, 153);
  final day = e - _fdiv(153 * m + 2, 5) + 1;
  final month = m + 3 - 12 * _fdiv(m, 10);
  final year = b * 100 + d - 4800 + _fdiv(m, 10);
  return GregDate(year, month, day);
}

/// Julian Day Number of an Ethiopian date.
int ethToJDN(int year, int month, int day) =>
    jdEpochOffsetAmeteMihret +
    365 * (year - 1) +
    _fdiv(year, 4) +
    30 * (month - 1) +
    day;

/// Ethiopian date of a Julian Day Number.
EthDate jdnToEth(int jdn) {
  final daysSinceEpoch = jdn - jdEpochOffsetAmeteMihret;
  var year = _fdiv(4 * daysSinceEpoch + 1463, 1461);
  var priorDays = daysSinceEpoch - (365 * (year - 1) + _fdiv(year, 4));
  if (priorDays <= 0) {
    year -= 1;
    priorDays = daysSinceEpoch - (365 * (year - 1) + _fdiv(year, 4));
  }
  final month = _fdiv(priorDays - 1, 30) + 1;
  final day = (priorDays - 1) % 30 + 1;
  return EthDate(year, month, day);
}

// ─── Leap years & month length ─────────────────────────────────────

/// Whether [year] is an Ethiopian leap year (Pagume has 6 days). This is the
/// year before a Gregorian leap year, e.g. 2015 (ending Sep 2023).
bool isEthiopianLeapYear(int year) => year % 4 == 3;

/// Days in an Ethiopian month: 30 for months 1–12, 5 or 6 for month 13
/// (Pagume), 0 for an out-of-range month.
int getDaysInMonth(int year, int month) {
  if (month == 13) return isEthiopianLeapYear(year) ? 6 : 5;
  if (month >= 1 && month <= 12) return 30;
  return 0;
}

/// Reads `(year, month, day)` from an [EthDate], a [GregDate], or three ints.
(int, int, int) _ymd(
  Object input,
  int? month,
  int? day, {
  required String fn,
  int fallback = 1,
}) {
  if (input is EthDate) return (input.year, input.month, input.day);
  if (input is GregDate) return (input.year, input.month, input.day);
  if (input is int) return (input, month ?? fallback, day ?? fallback);
  throw ArgumentError.value(input, 'input', 'Invalid arguments passed to $fn');
}

/// Whether the Ethiopian date exists: month 1–13 and a day within that month.
///
/// Call it as `isValidEthDate(2017, 2, 27)` or `isValidEthDate(ethDate)`.
bool isValidEthDate(Object date, [int? month, int? day]) {
  if (date is! EthDate && date is! int) return false;
  final (y, m, d) = _ymd(date, month, day, fn: 'isValidEthDate', fallback: 0);
  if (m < 1 || m > 13) return false;
  if (d < 1 || d > getDaysInMonth(y, m)) return false;
  return true;
}

// ─── Calendar conversion ───────────────────────────────────────────

final RegExp _dateOnlyIso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');

/// Converts a Gregorian date to Ethiopian.
///
/// [input] may be:
/// * three ints: `toEthiopian(2023, 9, 12)`
/// * a [GregDate]
/// * a [DateTime] (its local date is used)
/// * a string: a date-only ISO string such as `2023-09-12` is read as that
///   calendar day (never shifted by time zone); other strings are parsed with
///   [DateTime.tryParse] and converted to local time, or split on `-` `/` `.`.
///
/// Throws an [ArgumentError] for an unreadable input.
EthDate toEthiopian(Object input, [int? month, int? day]) {
  int y, m, d;
  if (input is DateTime) {
    (y, m, d) = (input.year, input.month, input.day);
  } else if (input is String) {
    (y, m, d) = _gregPartsFromString(input, 'toEthiopian');
  } else {
    (y, m, d) = _ymd(input, month, day, fn: 'toEthiopian');
  }
  return jdnToEth(gregToJDN(y, m, d));
}

(int, int, int) _gregPartsFromString(String s, String fn) {
  final dateOnly = _dateOnlyIso.firstMatch(s.trim());
  if (dateOnly != null) {
    return (
      int.parse(dateOnly[1]!),
      int.parse(dateOnly[2]!),
      int.parse(dateOnly[3]!),
    );
  }
  final parsed = DateTime.tryParse(s.trim())?.toLocal();
  if (parsed != null) return (parsed.year, parsed.month, parsed.day);
  final parts = s.split(RegExp(r'[-/.]')).map(_parseLeadingInt).toList();
  if (parts.length >= 3 &&
      parts[0] != null &&
      parts[1] != null &&
      parts[2] != null) {
    return (parts[0]!, parts[1]!, parts[2]!);
  }
  throw ArgumentError.value(s, 'input', 'Invalid date string passed to $fn');
}

/// Like JavaScript `parseInt`: reads leading digits, ignoring what follows.
int? _parseLeadingInt(String s) {
  final m = RegExp(r'^\s*([+-]?\d+)').firstMatch(s);
  return m == null ? null : int.parse(m[1]!);
}

/// Converts an Ethiopian date to Gregorian.
///
/// Call it as `toGregorian(2016, 1, 1)` or `toGregorian(ethDate)`.
GregDate toGregorian(Object input, [int? month, int? day]) {
  if (input is! EthDate && input is! int) {
    throw ArgumentError.value(
        input, 'input', 'Invalid arguments passed to toGregorian');
  }
  final (y, m, d) = _ymd(input, month, day, fn: 'toGregorian');
  return jdnToGreg(ethToJDN(y, m, d));
}

/// Converts an Ethiopian date (and optional time) to a local [DateTime].
///
/// Call it with numbers, `toGregorianDate(2017, 2, 27, 8, 30)`, where the
/// hour is already a Gregorian 24-hour hour; or with an [EthDate] /
/// [EthDateTime]. When an [EthDateTime] has an `ampm`, its hour is read on the
/// Ethiopian 12-hour clock and converted with [toGregorianTime].
DateTime toGregorianDate(
  Object input, [
  int? month,
  int? day,
  int? hour,
  int? minute,
  int? second,
]) {
  int ethYear, ethMonth, ethDay;
  var ethHour = 0, ethMin = 0, ethSec = 0;
  EthAMPM? ethAmpm;

  if (input is EthDate) {
    (ethYear, ethMonth, ethDay) = (input.year, input.month, input.day);
    if (input is EthDateTime) {
      ethHour = input.hour ?? 0;
      ethMin = input.minute ?? 0;
      ethSec = input.second ?? 0;
      ethAmpm = input.ampm;
    }
  } else if (input is int) {
    ethYear = input;
    ethMonth = month ?? 1;
    ethDay = day ?? 1;
    ethHour = hour ?? 0;
    ethMin = minute ?? 0;
    ethSec = second ?? 0;
  } else {
    throw ArgumentError.value(
        input, 'input', 'Invalid arguments passed to toGregorianDate');
  }

  final greg = toGregorian(ethYear, ethMonth, ethDay);
  var gregHour = ethHour;
  var gregMin = ethMin;
  if (ethAmpm != null) {
    final conv = toGregorianTime(ethHour, ethMin, ethAmpm);
    gregHour = conv.hour;
    gregMin = conv.minute;
  }
  return DateTime(greg.year, greg.month, greg.day, gregHour, gregMin, ethSec);
}

// ─── Day of the week ───────────────────────────────────────────────

/// Weekday of an Ethiopian date: 0 = Sunday (እሑድ) … 6 = Saturday (ቅዳሜ).
///
/// Call it as `getDayOfWeek(2016, 1, 1)` or `getDayOfWeek(ethDate)`.
int getDayOfWeek(Object date, [int? month, int? day]) {
  final (y, m, d) = _ymd(date, month, day, fn: 'getDayOfWeek');
  return (ethToJDN(y, m, d) + 1) % 7;
}

/// Weekday (0 = Sunday) of the first day of an Ethiopian month.
int getFirstDayOfMonth(int year, int month) => getDayOfWeek(year, month, 1);

/// Weekday name of an Ethiopian date.
///
/// [date] is an [EthDate] or a `(year, month, day)` record:
/// `getEthDayName((2016, 1, 1))` → ማክሰኞ.
/// [locale] `en` gives transliterated names (Maksegno); [short] gives the
/// abbreviation (ማክ, or the first three letters in English).
String getEthDayName(
  Object date, {
  EthLocale locale = EthLocale.am,
  bool short = false,
}) {
  final int dow;
  if (date is EthDate) {
    dow = getDayOfWeek(date);
  } else if (date is (int, int, int)) {
    dow = getDayOfWeek(date.$1, date.$2, date.$3);
  } else {
    throw ArgumentError.value(
        date, 'date', 'Expected an EthDate or a (year, month, day) record');
  }
  if (locale == EthLocale.en) {
    return short ? ethDaysEn[dow].substring(0, 3) : ethDaysEn[dow];
  }
  return short ? ethDaysShort[dow] : ethDays[dow];
}

// ─── Time ──────────────────────────────────────────────────────────

/// The Amharic time-of-day period for a 24-hour Gregorian hour.
///
/// Default ranges:
/// * 00:00–00:59 → እኩለ ሌሊት (midnight)
/// * 01:00–04:59 → ሌሊት (late night)
/// * 05:00–05:59 → ንጋት (dawn)
/// * 06:00–11:59 → ጠዋት (morning)
/// * 12:00–16:59 → ከሰዓት (afternoon)
/// * 17:00–17:59 → ወደ ማታ (dusk)
/// * 18:00–20:59 → ምሽት (evening)
/// * 21:00–23:59 → ማታ (night)
///
/// Pass an [EthTimePeriodConfig] to move any of the boundaries.
EthTimePeriod getEthTimePeriod(int gregHour, [EthTimePeriodConfig? config]) {
  final hour = gregHour % 24;
  final midnightHour = config?.midnightHour ?? 0;
  final dawnStart = config?.dawnStart ?? 5;
  final morningStart = config?.morningStart ?? 6;
  final afternoonStart = config?.afternoonStart ?? 12;
  final duskStart = config?.duskStart ?? 17;
  final eveningStart = config?.eveningStart ?? 18;
  final nightStart = config?.nightStart ?? 21;

  if (hour == midnightHour) return EthTimePeriod.midnight;
  if (hour >= nightStart) return EthTimePeriod.night;
  if (hour >= eveningStart) return EthTimePeriod.evening;
  if (hour >= duskStart) return EthTimePeriod.dusk;
  if (hour >= afternoonStart) return EthTimePeriod.afternoon;
  if (hour >= morningStart) return EthTimePeriod.morning;
  if (hour >= dawnStart) return EthTimePeriod.dawn;
  // Everything else (including before lateNightStart) is late night.
  return EthTimePeriod.lateNight;
}

/// Converts a 24-hour Gregorian time to the Ethiopian 12-hour clock.
///
/// `toEthiopianTime(7, 30)` → 1:30 ቀን.
EthTime toEthiopianTime(int gregHour, int gregMinute) {
  final ampm = gregHour >= 6 && gregHour < 18 ? EthAMPM.day : EthAMPM.night;
  var ethHour = (gregHour + 6) % 12;
  if (ethHour == 0) ethHour = 12;
  return EthTime(ethHour, gregMinute, ampm);
}

/// Converts an Ethiopian 12-hour time to a 24-hour Gregorian time.
///
/// [ampm] is an [EthAMPM] or an [EthTimePeriod]; ንጋት, ምሽት, ማታ, ሌሊት and
/// እኩለ ሌሊት are in the night half. `toGregorianTime(6, 0, EthAMPM.night)` →
/// 00:00.
GregTime toGregorianTime(int ethHour, int ethMinute, EthClockLabel ampm) {
  var gregHour = ethHour + 6;
  if (ethHour == 12) gregHour = 6;
  if (ampm.isNightHalf) gregHour += 12;
  return GregTime(gregHour % 24, ethMinute);
}

// ─── Gregorian helpers ─────────────────────────────────────────────

/// Weekday (0 = Sunday) of the first day of a Gregorian month.
int getGregFirstDayOfMonth(int year, int month) =>
    DateTime.utc(year, month, 1).weekday % 7;

/// Days in a Gregorian month.
int getGregDaysInMonth(int year, int month) =>
    DateTime.utc(year, month + 1, 0).day;

/// 24-hour → 12-hour Gregorian: `toGregorianTime12h(0)` → 12 AM.
GregHour12 toGregorianTime12h(int hour24) {
  final ampm = hour24 >= 12 ? GregAMPM.pm : GregAMPM.am;
  var hour = hour24 % 12;
  if (hour == 0) hour = 12;
  return GregHour12(hour, ampm);
}

/// 12-hour → 24-hour Gregorian: `toGregorianTime24h(12, GregAMPM.am)` → 0.
int toGregorianTime24h(int hour12, GregAMPM ampm) {
  var hour24 = hour12;
  if (ampm == GregAMPM.pm && hour12 < 12) hour24 += 12;
  if (ampm == GregAMPM.am && hour12 == 12) hour24 = 0;
  return hour24;
}

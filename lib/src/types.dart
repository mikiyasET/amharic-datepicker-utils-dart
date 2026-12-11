/// Shared value types for the Ethiopian and Gregorian calendars.
library;

/// Something that can name a half of the Ethiopian 12-hour clock: either an
/// [EthAMPM] value or one of the eight [EthTimePeriod]s.
///
/// [toGregorianTime] accepts both, because a period also tells which half of
/// the day it belongs to.
abstract interface class EthClockLabel {
  /// The Amharic text, e.g. `ቀን` or `ወደ ማታ`.
  String get label;

  /// Whether this label belongs to the night half of the Ethiopian clock
  /// (Gregorian 18:00 – 05:59).
  bool get isNightHalf;
}

/// The two halves of the Ethiopian 12-hour clock, used for time conversion.
///
/// * [day] — `ቀን`, Gregorian 06:00 – 17:59
/// * [night] — `ማታ`, Gregorian 18:00 – 05:59
///
/// Not to be confused with the eight display periods of [EthTimePeriod].
enum EthAMPM implements EthClockLabel {
  /// ቀን — the day half (06:00 – 17:59).
  day('ቀን'),

  /// ማታ — the night half (18:00 – 05:59).
  night('ማታ');

  const EthAMPM(this.label);

  @override
  final String label;

  @override
  bool get isNightHalf => this == night;

  /// Looks up a value by its Amharic [label] (`ቀን` or `ማታ`). Returns `null`
  /// for anything else.
  static EthAMPM? tryParse(String? label) {
    for (final v in values) {
      if (v.label == label) return v;
    }
    return null;
  }

  @override
  String toString() => label;
}

/// The eight Amharic time-of-day periods, used for display labels.
///
/// See [getEthTimePeriod] for the default hour ranges.
enum EthTimePeriod implements EthClockLabel {
  /// ንጋት — dawn (default 05:00 – 05:59).
  dawn('ንጋት', true),

  /// ጠዋት — morning (default 06:00 – 11:59).
  morning('ጠዋት', false),

  /// ከሰዓት — afternoon (default 12:00 – 16:59).
  afternoon('ከሰዓት', false),

  /// ወደ ማታ — dusk (default 17:00 – 17:59).
  dusk('ወደ ማታ', false),

  /// ምሽት — evening (default 18:00 – 20:59).
  evening('ምሽት', true),

  /// ማታ — night (default 21:00 – 23:59).
  night('ማታ', true),

  /// ሌሊት — late night (default 01:00 – 04:59).
  lateNight('ሌሊት', true),

  /// እኩለ ሌሊት — midnight (default 00:00 – 00:59).
  midnight('እኩለ ሌሊት', true);

  const EthTimePeriod(this.label, this.isNightHalf);

  @override
  final String label;

  @override
  final bool isNightHalf;

  /// Looks up a period by its Amharic [label]. Returns `null` for anything else.
  static EthTimePeriod? tryParse(String? label) {
    for (final v in values) {
      if (v.label == label) return v;
    }
    return null;
  }

  @override
  String toString() => label;
}

/// Gregorian AM / PM.
enum GregAMPM {
  /// Before noon.
  am('AM'),

  /// Noon and after.
  pm('PM');

  const GregAMPM(this.label);

  /// `AM` or `PM`.
  final String label;

  /// Looks up a value by its [label] (`AM` / `PM`, case-insensitive).
  static GregAMPM? tryParse(String? label) {
    final l = label?.toUpperCase();
    for (final v in values) {
      if (v.label == l) return v;
    }
    return null;
  }

  @override
  String toString() => label;
}

/// Language of names produced by the formatting helpers.
enum EthLocale {
  /// Amharic (Ge'ez script).
  am,

  /// English / transliterated.
  en,
}

/// A date in the Ethiopian calendar. [month] runs 1–13; month 13 is ጳጉሜ
/// (Pagume) with 5 days, or 6 in a leap year.
class EthDate {
  /// Creates an Ethiopian date. No validation is done; see [isValidEthDate].
  const EthDate(this.year, this.month, this.day);

  /// Ethiopian year (Amete Mihret).
  final int year;

  /// Month, 1–13.
  final int month;

  /// Day of month, 1–30 (1–5/6 in Pagume).
  final int day;

  /// A copy with the given fields replaced.
  EthDate copyWith({int? year, int? month, int? day}) =>
      EthDate(year ?? this.year, month ?? this.month, day ?? this.day);

  /// `{year, month, day}` as a map.
  Map<String, int> toMap() => {'year': year, 'month': month, 'day': day};

  @override
  bool operator ==(Object other) =>
      other is EthDate &&
      other.runtimeType == runtimeType &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'EthDate($year, $month, $day)';
}

/// An Ethiopian date with an optional time on the Ethiopian 12-hour clock.
class EthDateTime extends EthDate {
  /// Creates an Ethiopian date and time. [hour] is on the Ethiopian 12-hour
  /// clock (1–12) when [ampm] is given.
  const EthDateTime(
    super.year,
    super.month,
    super.day, {
    this.hour,
    this.minute,
    this.second,
    this.ampm,
  });

  /// Hour, 1–12 on the Ethiopian clock.
  final int? hour;

  /// Minute, 0–59.
  final int? minute;

  /// Second, 0–59.
  final int? second;

  /// Which half of the Ethiopian clock [hour] is in.
  final EthAMPM? ampm;

  /// The date part only.
  EthDate get date => EthDate(year, month, day);

  @override
  bool operator ==(Object other) =>
      other is EthDateTime &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute &&
      other.second == second &&
      other.ampm == ampm;

  @override
  int get hashCode => Object.hash(year, month, day, hour, minute, second, ampm);

  @override
  String toString() =>
      'EthDateTime($year, $month, $day, hour: $hour, minute: $minute, second: $second, ampm: $ampm)';
}

/// A date in the Gregorian calendar.
class GregDate {
  /// Creates a Gregorian date. [month] runs 1–12.
  const GregDate(this.year, this.month, this.day);

  /// Gregorian year.
  final int year;

  /// Month, 1–12.
  final int month;

  /// Day of month.
  final int day;

  /// `{year, month, day}` as a map.
  Map<String, int> toMap() => {'year': year, 'month': month, 'day': day};

  @override
  bool operator ==(Object other) =>
      other is GregDate &&
      other.runtimeType == runtimeType &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'GregDate($year, $month, $day)';
}

/// A Gregorian date with an optional 12-hour time.
class GregDateTime extends GregDate {
  /// Creates a Gregorian date and time.
  const GregDateTime(
    super.year,
    super.month,
    super.day, {
    this.hour,
    this.minute,
    this.second,
    this.ampm,
  });

  /// Hour.
  final int? hour;

  /// Minute.
  final int? minute;

  /// Second.
  final int? second;

  /// AM / PM.
  final GregAMPM? ampm;

  @override
  bool operator ==(Object other) =>
      other is GregDateTime &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute &&
      other.second == second &&
      other.ampm == ampm;

  @override
  int get hashCode => Object.hash(year, month, day, hour, minute, second, ampm);

  @override
  String toString() =>
      'GregDateTime($year, $month, $day, hour: $hour, minute: $minute, second: $second, ampm: $ampm)';
}

/// A time on the Ethiopian 12-hour clock, as returned by [toEthiopianTime].
class EthTime {
  /// Creates an Ethiopian clock time.
  const EthTime(this.hour, this.minute, this.ampm);

  /// Hour, 1–12.
  final int hour;

  /// Minute, 0–59.
  final int minute;

  /// Day or night half.
  final EthAMPM ampm;

  @override
  bool operator ==(Object other) =>
      other is EthTime &&
      other.hour == hour &&
      other.minute == minute &&
      other.ampm == ampm;

  @override
  int get hashCode => Object.hash(hour, minute, ampm);

  @override
  String toString() => 'EthTime($hour:$minute ${ampm.label})';
}

/// A 24-hour Gregorian time, as returned by [toGregorianTime].
class GregTime {
  /// Creates a 24-hour time.
  const GregTime(this.hour, this.minute);

  /// Hour, 0–23.
  final int hour;

  /// Minute, 0–59.
  final int minute;

  @override
  bool operator ==(Object other) =>
      other is GregTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'GregTime($hour:$minute)';
}

/// A 12-hour Gregorian hour, as returned by [toGregorianTime12h].
class GregHour12 {
  /// Creates a 12-hour Gregorian hour.
  const GregHour12(this.hour, this.ampm);

  /// Hour, 1–12.
  final int hour;

  /// AM / PM.
  final GregAMPM ampm;

  @override
  bool operator ==(Object other) =>
      other is GregHour12 && other.hour == hour && other.ampm == ampm;

  @override
  int get hashCode => Object.hash(hour, ampm);

  @override
  String toString() => 'GregHour12($hour ${ampm.label})';
}

/// Start hours (Gregorian, 0–23) of the eight periods used by
/// [getEthTimePeriod]. Every field is optional; unset ones use the default.
class EthTimePeriodConfig {
  /// Creates a period configuration.
  const EthTimePeriodConfig({
    this.midnightHour,
    this.lateNightStart,
    this.dawnStart,
    this.morningStart,
    this.afternoonStart,
    this.duskStart,
    this.eveningStart,
    this.nightStart,
  });

  /// The hour that is እኩለ ሌሊት. Default 0.
  final int? midnightHour;

  /// Start of ሌሊት. Default 1.
  final int? lateNightStart;

  /// Start of ንጋት. Default 5.
  final int? dawnStart;

  /// Start of ጠዋት. Default 6.
  final int? morningStart;

  /// Start of ከሰዓት. Default 12.
  final int? afternoonStart;

  /// Start of ወደ ማታ. Default 17.
  final int? duskStart;

  /// Start of ምሽት. Default 18.
  final int? eveningStart;

  /// Start of ማታ. Default 21.
  final int? nightStart;
}

/// Options for [formatEthiopian].
class FormatOptions {
  /// Creates formatting options.
  const FormatOptions({
    this.locale = EthLocale.am,
    this.format,
    this.useGeez = false,
    this.periodConfig,
  });

  /// Language of month, weekday and era names. Default Amharic.
  final EthLocale locale;

  /// A preset name or a pattern. Used when no pattern is passed to
  /// [formatEthiopian] directly. Default `long`.
  final String? format;

  /// Render `YYYY`, `DD` and `D` as Ge'ez numerals.
  final bool useGeez;

  /// Hour ranges for the `a` (time period) token.
  final EthTimePeriodConfig? periodConfig;
}

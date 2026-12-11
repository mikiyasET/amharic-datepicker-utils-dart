/// Parsing and formatting of Ethiopian dates.
library;

import 'calendar.dart';
import 'data.dart';
import 'geez.dart';
import 'types.dart';

final _separators = RegExp(r'፣|፡|,');
final _spaces = RegExp(r'\s+');
final _isoLike = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$');
final _dmy = RegExp(r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})$');
final _geezRun = RegExp('[፩-፼]+');
final _digits = RegExp(r'\d+');

/// Reads an Ethiopian date from text, or returns `null`.
///
/// Understands:
/// * `2017-02-27`, `2017/02/27`, `2017.02.27` (year first)
/// * `27/02/2017`, `27-02-2017` (day first)
/// * Ge'ez numerals with an Amharic month: `ጥቅምት ፳፯ ፳፻፲፯`
/// * a month name (Amharic or transliterated) with digits:
///   `ጥቅምት 27, 2017 ዓ.ም`, `Tikimt 27 2017`, `2017 Tikimt 27`
///
/// Only dates that pass [isValidEthDate] are returned.
EthDate? parseEthiopianDate(String? str) {
  if (str == null || str.isEmpty) return null;
  final clean =
      str.trim().replaceAll(_separators, ' ').replaceAll(_spaces, ' ');

  // 1. ISO-like: YYYY-MM-DD or YYYY/MM/DD
  final iso = _isoLike.firstMatch(clean);
  if (iso != null) {
    final y = int.parse(iso[1]!),
        m = int.parse(iso[2]!),
        d = int.parse(iso[3]!);
    if (isValidEthDate(y, m, d)) return EthDate(y, m, d);
  }

  // 2. DMY: DD/MM/YYYY or DD-MM-YYYY
  final dmy = _dmy.firstMatch(clean);
  if (dmy != null) {
    final d = int.parse(dmy[1]!),
        m = int.parse(dmy[2]!),
        y = int.parse(dmy[3]!);
    if (isValidEthDate(y, m, d)) return EthDate(y, m, d);
  }

  // 3. Ge'ez formatted: e.g. "ጥቅምት ፳፯ ፳፻፲፯"
  final geezTokens = _geezRun.allMatches(clean).map((m) => m[0]!).toList();
  if (geezTokens.length >= 2) {
    final d = fromGeez(geezTokens[0]);
    final y = fromGeez(geezTokens[1]);
    for (var m = 0; m < 13; m++) {
      if (clean.contains(ethMonths[m]) && isValidEthDate(y, m + 1, d)) {
        return EthDate(y, m + 1, d);
      }
    }
  }

  // 4. Textual month names: e.g. "ጥቅምት 27, 2017" or "Tikimt 27, 2017"
  final lower = clean.toLowerCase();
  for (var m = 0; m < 13; m++) {
    if (clean.contains(ethMonths[m]) ||
        lower.contains(ethMonthsEn[m].toLowerCase())) {
      final nums =
          _digits.allMatches(clean).map((x) => int.parse(x[0]!)).toList();
      if (nums.length >= 2) {
        final n1 = nums[0], n2 = nums[1];
        final (day, year) = n1 > 31 ? (n2, n1) : (n1, n2);
        if (isValidEthDate(year, m + 1, day)) return EthDate(year, m + 1, day);
      }
    }
  }

  return null;
}

/// Named patterns accepted by [formatEthiopian] (Amharic / English):
///
/// | name | Amharic pattern | English pattern |
/// |---|---|---|
/// | `full` | `dddd፣ MMMM D [ቀን] YYYY ERA` | `dddd, MMMM D, YYYY ERA` |
/// | `long` | `MMMM D, YYYY ERA` | same |
/// | `medium` | `MMMM D, YYYY` | same |
/// | `short` | `DD/MM/YYYY` | same |
/// | `iso` | `YYYY-MM-DD` | same |
/// | `geez` | `MMMM G [ቀን] GG ERA` | `MMMM G, GG ERA` |
/// | `time` | `a h:mm` | same |
/// | `datetime` | `MMMM D, YYYY ERA (a h:mm)` | `MMMM D, YYYY ERA (h:mm a)` |
Map<String, String> formatPresets(EthLocale locale) {
  final isAm = locale == EthLocale.am;
  return {
    'full': isAm ? 'dddd፣ MMMM D [ቀን] YYYY ERA' : 'dddd, MMMM D, YYYY ERA',
    'long': 'MMMM D, YYYY ERA',
    'medium': 'MMMM D, YYYY',
    'short': 'DD/MM/YYYY',
    'iso': 'YYYY-MM-DD',
    'geez': isAm ? 'MMMM G [ቀን] GG ERA' : 'MMMM G, GG ERA',
    'time': 'a h:mm',
    'datetime':
        isAm ? 'MMMM D, YYYY ERA (a h:mm)' : 'MMMM D, YYYY ERA (h:mm a)',
  };
}

final _tokenRegex = RegExp(
    r'\[([^\]]+)\]|YYYY|YY|GG|G|MMMM|MMM|MM|M|DD|D|dddd|ddd|ERA|hh|h|HH|H|mm|m|ss|s|a|A');

/// Formats an Ethiopian date as text.
///
/// [date] may be an [EthDate] / [EthDateTime], a [DateTime] (converted to
/// the Ethiopian date and clock), or a string ([parseEthiopianDate] first,
/// then [DateTime.tryParse]). An unreadable string is returned unchanged.
///
/// [pattern] is a preset name (see [formatPresets]) or a pattern built from
/// these tokens; text in `[brackets]` is copied as is:
///
/// | token | meaning |
/// |---|---|
/// | `YYYY` / `YY` | year / its last two digits |
/// | `GG` / `G` | year / day in Ge'ez numerals |
/// | `MMMM` / `MMM` / `MM` / `M` | month name / short name / 2-digit / number |
/// | `DD` / `D` | 2-digit day / day |
/// | `dddd` / `ddd` | weekday / short weekday |
/// | `ERA` | ዓ.ም (A.M. in English) |
/// | `hh` `h` `HH` `H` | Ethiopian hour (12-hour clock) |
/// | `mm` `m` / `ss` `s` | minute / second |
/// | `a` | time-of-day period (ጠዋት, ከሰዓት …) |
/// | `A` | ቀን / ማታ |
///
/// Without [pattern], `options.format` is used, then `long`.
String formatEthiopian(
  Object date, [
  String? pattern,
  FormatOptions options = const FormatOptions(),
]) {
  final isAm = options.locale == EthLocale.am;

  EthDateTime eth;
  if (date is DateTime) {
    eth = _fromDateTime(date);
  } else if (date is String) {
    final parsed = parseEthiopianDate(date);
    if (parsed != null) {
      eth = EthDateTime(parsed.year, parsed.month, parsed.day);
    } else {
      final gd = DateTime.tryParse(date.trim());
      if (gd == null) return date;
      eth = _fromDateTime(gd.toLocal());
    }
  } else if (date is EthDateTime) {
    eth = date;
  } else if (date is EthDate) {
    eth = EthDateTime(date.year, date.month, date.day);
  } else {
    return date.toString();
  }

  final name = pattern ?? options.format ?? 'long';
  final actualPattern = formatPresets(options.locale)[name] ?? name;

  String pad(int n) => n.toString().padLeft(2, '0');
  final dow = getDayOfWeek(eth.year, eth.month, eth.day);
  final mi = eth.month - 1;
  final monthName = isAm ? ethMonths[mi] : ethMonthsEn[mi];
  final shortMonth =
      isAm ? ethMonthsShort[mi] : ethMonthsEn[mi].substring(0, 3);
  final dayName = isAm ? ethDays[dow] : ethDaysEn[dow];
  final shortDay = isAm ? ethDaysShort[dow] : ethDaysEn[dow].substring(0, 3);
  final era = isAm ? 'ዓ.ም' : 'A.M.';

  final hour = eth.hour ?? 12;
  final minute = eth.minute ?? 0;
  final second = eth.second ?? 0;
  final ampm = eth.ampm ?? EthAMPM.day;
  final gregTime = toGregorianTime(hour, minute, ampm);
  final period = getEthTimePeriod(gregTime.hour, options.periodConfig);
  final yearStr = '${eth.year}';

  final tokens = <String, String>{
    'YYYY': options.useGeez ? toGeez(eth.year) : yearStr,
    'YY': yearStr.length > 2 ? yearStr.substring(yearStr.length - 2) : yearStr,
    'GG': toGeez(eth.year),
    'G': toGeez(eth.day),
    'MMMM': monthName,
    'MMM': shortMonth,
    'MM': pad(eth.month),
    'M': '${eth.month}',
    'DD': options.useGeez ? toGeez(eth.day) : pad(eth.day),
    'D': options.useGeez ? toGeez(eth.day) : '${eth.day}',
    'dddd': dayName,
    'ddd': shortDay,
    'ERA': era,
    'hh': pad(hour),
    'h': '$hour',
    'HH': pad(hour),
    'H': '$hour',
    'mm': pad(minute),
    'm': '$minute',
    'ss': pad(second),
    's': '$second',
    'a': period.label,
    'A': ampm.label,
  };

  return actualPattern.replaceAllMapped(_tokenRegex, (m) {
    final escaped = m[1];
    if (escaped != null) return escaped;
    return tokens[m[0]] ?? m[0]!;
  });
}

/// Alias of [formatEthiopian].
String formatEthDate(
  Object date, [
  String? pattern,
  FormatOptions options = const FormatOptions(),
]) =>
    formatEthiopian(date, pattern, options);

EthDateTime _fromDateTime(DateTime d) {
  final ethD = toEthiopian(d);
  final ethT = toEthiopianTime(d.hour, d.minute);
  return EthDateTime(ethD.year, ethD.month, ethD.day,
      hour: ethT.hour, minute: ethT.minute, second: d.second, ampm: ethT.ampm);
}

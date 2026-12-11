/// Date arithmetic and comparison for Ethiopian dates.
library;

import 'calendar.dart';
import 'types.dart';

int _jdn(EthDate d) => ethToJDN(d.year, d.month, d.day);

/// [date] plus [days] days (negative to go back). The result is a plain
/// [EthDate]; any time on an [EthDateTime] is dropped.
EthDate addDays(EthDate date, int days) => jdnToEth(_jdn(date) + days);

/// [date] minus [days] days.
EthDate subDays(EthDate date, int days) => addDays(date, -days);

/// [date] plus [months] months, counting Pagume as a month (13 per year).
/// The day is clamped to the length of the target month.
EthDate addMonths(EthDate date, int months) {
  final totalMonths = (date.year - 1) * 13 + (date.month - 1) + months;
  final year = (totalMonths - totalMonths % 13) ~/ 13 + 1;
  final month = totalMonths % 13 + 1;
  final maxDay = getDaysInMonth(year, month);
  return EthDate(year, month, date.day < maxDay ? date.day : maxDay);
}

/// [date] minus [months] months.
EthDate subMonths(EthDate date, int months) => addMonths(date, -months);

/// [date] plus [years] years. Pagume 6 becomes Pagume 5 in a non-leap year.
EthDate addYears(EthDate date, int years) {
  final year = date.year + years;
  final maxDay = getDaysInMonth(year, date.month);
  return EthDate(year, date.month, date.day < maxDay ? date.day : maxDay);
}

/// [date] minus [years] years.
EthDate subYears(EthDate date, int years) => addYears(date, -years);

/// Number of days from [d2] to [d1] (positive when [d1] is later).
int diffDays(EthDate d1, EthDate d2) => _jdn(d1) - _jdn(d2);

/// -1, 0 or 1 as [d1] is before, the same day as, or after [d2].
int compareEthDates(EthDate d1, EthDate d2) {
  final j1 = _jdn(d1), j2 = _jdn(d2);
  if (j1 < j2) return -1;
  if (j1 > j2) return 1;
  return 0;
}

/// Whether [d1] and [d2] are the same day (times are ignored).
bool isSameEthDate(EthDate d1, EthDate d2) =>
    d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;

/// Whether [d1] is an earlier day than [d2].
bool isBeforeEthDate(EthDate d1, EthDate d2) => compareEthDates(d1, d2) == -1;

/// Whether [d1] is a later day than [d2].
bool isAfterEthDate(EthDate d1, EthDate d2) => compareEthDates(d1, d2) == 1;

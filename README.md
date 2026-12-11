# amharic_datepicker_utils

Ethiopian (Amharic) calendar and time utilities in pure Dart. No dependencies:
works on the Dart VM, the web, servers and Flutter.

This is the Dart version of the JavaScript package
[`amharic-datepicker-utils`](https://www.npmjs.com/package/amharic-datepicker-utils),
with the same features and the same results. For a Flutter date picker built on
it, see [`amharic_datepicker`](https://pub.dev/packages/amharic_datepicker).

- Ethiopian ↔ Gregorian conversion through Julian Day Numbers
- Leap years and ጳጉሜ (Pagume, month 13)
- The Ethiopian 12-hour clock (ቀን / ማታ) and the eight Amharic time-of-day periods
- Ge'ez numerals (፩ ፪ ፫ … ፻ ፼), in both directions
- Formatting with presets and tokens, in Amharic or English; parsing
- Date math and comparison

## Install

```bash
dart pub add amharic_datepicker_utils
```

```dart
import 'package:amharic_datepicker_utils/amharic_datepicker_utils.dart';

void main() {
  print(toEthiopian(2023, 9, 12));             // EthDate(2016, 1, 1)
  print(toGregorian(2016, 1, 1));              // GregDate(2023, 9, 12)
  print(toEthiopian(DateTime.now()));          // today in the Ethiopian calendar

  final t = toEthiopianTime(7, 30);            // 7:30 Gregorian
  print('${t.hour}:${t.minute} ${t.ampm.label}'); // 1:30 ቀን
  print(getEthTimePeriod(14).label);           // ከሰዓት

  print(toGeez(2017));                         // ፳፻፲፯
  print(formatEthiopian(const EthDate(2017, 2, 27), 'full'));
  // ረቡዕ፣ ጥቅምት 27 ቀን 2017 ዓ.ም
}
```

## Types

| Type | Description |
|---|---|
| `EthDate(year, month, day)` | Ethiopian date. Month 1–13. Value equality. |
| `EthDateTime(year, month, day, {hour, minute, second, ampm})` | Ethiopian date with a time on the Ethiopian 12-hour clock. |
| `GregDate(year, month, day)` / `GregDateTime` | Gregorian date (and 12-hour time). |
| `EthAMPM` | `day` (ቀን, 06:00–17:59) / `night` (ማታ, 18:00–05:59). Used for time conversion. |
| `EthTimePeriod` | The eight display periods: `dawn` ንጋት, `morning` ጠዋት, `afternoon` ከሰዓት, `dusk` ወደ ማታ, `evening` ምሽት, `night` ማታ, `lateNight` ሌሊት, `midnight` እኩለ ሌሊት. |
| `GregAMPM` | `am` / `pm`. |
| `EthTime(hour, minute, ampm)` | Result of `toEthiopianTime`. |
| `GregTime(hour, minute)` | Result of `toGregorianTime` (24-hour). |
| `GregHour12(hour, ampm)` | Result of `toGregorianTime12h`. |
| `EthLocale` | `am` / `en`. |
| `EthTimePeriodConfig` | Start hours of the eight periods. |
| `FormatOptions` | `locale`, `format`, `useGeez`, `periodConfig`. |

Every enum has a `label` (the Amharic text, or `AM`/`PM`) and a `tryParse(label)`.
`EthAMPM` and `EthTimePeriod` both implement `EthClockLabel`, so either can be
passed to `toGregorianTime`. Keep the two apart: `EthAMPM` is the two-valued
half of the clock, `EthTimePeriod` is only a display label.

## Date conversion

| Function | Signature | Description |
|---|---|---|
| `toEthiopian` | `(int y, int m, int d)` · `(GregDate)` · `(DateTime)` · `(String)` → `EthDate` | Gregorian to Ethiopian. A date-only ISO string (`2023-09-12`) is read as that day in every time zone. Other strings go through `DateTime.tryParse` (then local time), or are split on `-` `/` `.`. Throws `ArgumentError` if unreadable. |
| `toGregorian` | `(int y, int m, int d)` · `(EthDate)` → `GregDate` | Ethiopian to Gregorian. |
| `toGregorianDate` | `(int y, int m, int d, [hour, minute, second])` · `(EthDate / EthDateTime)` → `DateTime` | A local `DateTime`. Numeric hours are Gregorian 24-hour; an `EthDateTime` with `ampm` is read on the Ethiopian clock. |
| `gregToJDN` / `jdnToGreg` | `(y, m, d) → int` / `(int) → GregDate` | Gregorian ↔ Julian Day Number. |
| `ethToJDN` / `jdnToEth` | `(y, m, d) → int` / `(int) → EthDate` | Ethiopian ↔ Julian Day Number. |
| `jdEpochOffsetAmeteMihret` | `1724220` | Epoch offset (`JD_EPOCH_OFFSET_AMETE_MIHRET` in JavaScript). |

## Calendar data

| Function | Signature | Description |
|---|---|---|
| `isEthiopianLeapYear` | `(int year) → bool` | `year % 4 == 3`: Pagume has 6 days. |
| `getDaysInMonth` | `(int year, int month) → int` | 30, or 5/6 for Pagume, 0 for an invalid month. |
| `isValidEthDate` | `(int y, int m, int d)` · `(EthDate)` → `bool` | Month 1–13 and a day inside it. |
| `getDayOfWeek` | `(int y, int m, int d)` · `(EthDate)` → `int` | 0 = Sunday (እሑድ) … 6 = Saturday. |
| `getFirstDayOfMonth` | `(int year, int month) → int` | Weekday of day 1. |
| `getEthDayName` | `(EthDate or (y, m, d) record, {locale, short}) → String` | ማክሰኞ, Maksegno, ማክ or Mak. |
| `getGregDaysInMonth` / `getGregFirstDayOfMonth` | `(int year, int month) → int` | Gregorian month length / weekday of day 1. |

Lists: `ethMonths`, `ethMonthsEn`, `ethMonthsShort`, `ethDays`, `ethDaysEn`,
`ethDaysShort`, `ethAMPMs`, `ethTimePeriods`, `gregMonths`, `gregDays`, `gregAMPMs`.

## Time

| Function | Signature | Description |
|---|---|---|
| `toEthiopianTime` | `(int gregHour, int gregMinute) → EthTime` | `(7, 30)` → 1:30 ቀን. |
| `toGregorianTime` | `(int ethHour, int ethMinute, EthClockLabel ampm) → GregTime` | `(6, 0, EthAMPM.night)` → 00:00. Accepts an `EthTimePeriod` too. |
| `getEthTimePeriod` | `(int gregHour, [EthTimePeriodConfig?]) → EthTimePeriod` | Display period of a 24-hour hour. |
| `toGregorianTime12h` | `(int hour24) → GregHour12` | `0` → 12 AM. |
| `toGregorianTime24h` | `(int hour12, GregAMPM) → int` | `(12, am)` → 0. |

Default periods: 00 እኩለ ሌሊት · 01–04 ሌሊት · 05 ንጋት · 06–11 ጠዋት · 12–16 ከሰዓት ·
17 ወደ ማታ · 18–20 ምሽት · 21–23 ማታ. Move any boundary with
`EthTimePeriodConfig(midnightHour, lateNightStart, dawnStart, morningStart, afternoonStart, duskStart, eveningStart, nightStart)`.

## Ge'ez numerals

| Function | Signature | Description |
|---|---|---|
| `toGeez` | `(int) → String` | `2017` → ፳፻፲፯, `1000000` → ፻፼. Zero and negatives stay as digits. |
| `fromGeez` | `(String) → int` | ፳፻፲፯ → 2017, ፼፼ → 100000000. |

## Formatting and parsing

```dart
const d = EthDateTime(2017, 2, 27, hour: 3, minute: 30, ampm: EthAMPM.day);
formatEthiopian(d, 'long');                       // ጥቅምት 27, 2017 ዓ.ም
formatEthiopian(d, 'long', const FormatOptions(locale: EthLocale.en)); // Tikimt 27, 2017 A.M.
formatEthiopian(d, 'dddd [date:] MMMM D (a h:mm)'); // ረቡዕ date: ጥቅምት 27 (ጠዋት 3:30)
formatEthiopian(DateTime(2024, 11, 6, 14, 30), 'time'); // ከሰዓት 8:30
parseEthiopianDate('Tikimt 27 2017');             // EthDate(2017, 2, 27)
```

`formatEthiopian(Object date, [String? pattern, FormatOptions options])` takes an
`EthDate` / `EthDateTime`, a `DateTime`, or a string. `formatEthDate` is an alias.

| Preset | Amharic | English |
|---|---|---|
| `full` | `dddd፣ MMMM D [ቀን] YYYY ERA` | `dddd, MMMM D, YYYY ERA` |
| `long` (default) | `MMMM D, YYYY ERA` | same |
| `medium` | `MMMM D, YYYY` | same |
| `short` | `DD/MM/YYYY` | same |
| `iso` | `YYYY-MM-DD` | same |
| `geez` | `MMMM G [ቀን] GG ERA` | `MMMM G, GG ERA` |
| `time` | `a h:mm` | same |
| `datetime` | `MMMM D, YYYY ERA (a h:mm)` | `MMMM D, YYYY ERA (h:mm a)` |

| Token | Output |
|---|---|
| `YYYY` / `YY` | Year / last two digits (`YYYY` is Ge'ez with `useGeez`) |
| `GG` / `G` | Year / day in Ge'ez |
| `MMMM` / `MMM` / `MM` / `M` | Month name / short name / `02` / `2` |
| `DD` / `D` | `07` / `7` (Ge'ez with `useGeez`) |
| `dddd` / `ddd` | Weekday / short weekday |
| `ERA` | ዓ.ም or A.M. |
| `hh` `h` `HH` `H` | Ethiopian hour |
| `mm` `m` `ss` `s` | Minute, second |
| `a` | Time-of-day period (ጠዋት …) |
| `A` | ቀን / ማታ |
| `[text]` | Literal text |

`parseEthiopianDate(String?) → EthDate?` reads `2017-02-27`, `2017/02/27`,
`27/02/2017`, `ጥቅምት 27, 2017 ዓ.ም`, `Tikimt 27 2017` and `ጥቅምት ፳፯ ፳፻፲፯`.
It returns `null` for anything else or for a date that does not exist.

## Date math and comparison

| Function | Signature | Description |
|---|---|---|
| `addDays` / `subDays` | `(EthDate, int) → EthDate` | Add or subtract days. |
| `addMonths` / `subMonths` | `(EthDate, int) → EthDate` | 13 months a year; the day is clamped (ሐምሌ 30 + 2 months → ጳጉሜ 5/6). |
| `addYears` / `subYears` | `(EthDate, int) → EthDate` | Pagume 6 becomes 5 in a non-leap year. |
| `diffDays` | `(EthDate a, EthDate b) → int` | `a − b` in days. |
| `compareEthDates` | `(EthDate, EthDate) → int` | -1, 0 or 1. |
| `isSameEthDate` / `isBeforeEthDate` / `isAfterEthDate` | `(EthDate, EthDate) → bool` | Day comparisons. |

## Differences from the JavaScript package

Dart has no overloads, so the functions that accept several argument shapes
take an `Object` first argument plus optional positional ints, and throw
`ArgumentError` for anything else. Time labels are enums (`EthAMPM.day.label == 'ቀን'`)
instead of strings, constant names are lowerCamelCase, and `getEthDayName` takes
its options as named parameters.

## License

MIT
